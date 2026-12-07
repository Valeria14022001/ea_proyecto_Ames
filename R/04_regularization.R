# Etapa 4: Regularización Ridge (L2) y Lasso (L1) con validación cruzada de 5 pliegues

source(here::here("R", "02_preprocessing.R"))

suppressPackageStartupMessages({
  library(glmnet)
  library(broom)
})

# 1. Matriz de diseño y partición fija de 5 pliegues (compartida con OLS)
pred_cols <- setdiff(names(train_processed), c(ID_COLS, TARGET_COL))
X_train   <- as.matrix(train_processed[, pred_cols])
y_train   <- train_processed[[TARGET_COL]]

set.seed(PROJECT_SEED)
cv_raw_folds <- rsample::vfold_cv(train_typed, v = 5, strata = dplyr::all_of(TARGET_COL))

foldid <- integer(nrow(train_typed))
for (k in seq_along(cv_raw_folds$splits)) {
  foldid[rsample::complement(cv_raw_folds$splits[[k]])] <- k
}

# 2. Ajuste de Ridge (alpha = 0) y Lasso (alpha = 1) mediante 5-fold CV
# standardize = FALSE porque step_normalize() ya estandarizó X en build_ames_recipe()
set.seed(PROJECT_SEED)
cv_ridge <- glmnet::cv.glmnet(
  x = X_train, y = y_train, alpha = 0,
  foldid = foldid, standardize = FALSE, type.measure = "mse"
)

set.seed(PROJECT_SEED)
cv_lasso <- glmnet::cv.glmnet(
  x = X_train, y = y_train, alpha = 1,
  foldid = foldid, standardize = FALSE, type.measure = "mse"
)

get_coef_vec <- function(cv_fit, s_val) {
  as.numeric(as.matrix(stats::coef(cv_fit, s = s_val))[, 1])
}

reg_lambdas <- tibble::tibble(
  model     = c("Ridge (L2)", "Ridge (L2)", "Lasso (L1)", "Lasso (L1)"),
  criterion = c("lambda.min", "lambda.1se", "lambda.min", "lambda.1se"),
  lambda    = c(cv_ridge$lambda.min, cv_ridge$lambda.1se, cv_lasso$lambda.min, cv_lasso$lambda.1se),
  n_nonzero = c(
    sum(get_coef_vec(cv_ridge, "lambda.min")[-1] != 0),
    sum(get_coef_vec(cv_ridge, "lambda.1se")[-1] != 0),
    sum(get_coef_vec(cv_lasso, "lambda.min")[-1] != 0),
    sum(get_coef_vec(cv_lasso, "lambda.1se")[-1] != 0)
  )
)
save_table_output(reg_lambdas, "04_regularization_lambdas")

# 3. Comparación de coeficientes: OLS vs. Ridge vs. Lasso (sin p-valores clásicos)
ols_full  <- stats::lm(SalePrice ~ ., data = train_processed |> dplyr::select(-dplyr::all_of(ID_COLS)))
ols_coefs <- stats::coef(ols_full)
names(ols_coefs) <- gsub("`", "", names(ols_coefs))

coef_names <- rownames(as.matrix(stats::coef(cv_lasso, s = "lambda.min")))

coef_comp <- tibble::tibble(
  term      = coef_names,
  ols_est   = as.numeric(ols_coefs[coef_names]),
  ridge_min = get_coef_vec(cv_ridge, "lambda.min"),
  ridge_1se = get_coef_vec(cv_ridge, "lambda.1se"),
  lasso_min = get_coef_vec(cv_lasso, "lambda.min"),
  lasso_1se = get_coef_vec(cv_lasso, "lambda.1se")
) |>
  dplyr::filter(term != "(Intercept)") |>
  dplyr::arrange(dplyr::desc(abs(lasso_min)))
save_table_output(coef_comp, "04_coefficients_comparison")

lasso_selected <- dplyr::filter(coef_comp, lasso_min != 0 | lasso_1se != 0)
save_table_output(lasso_selected, "04_lasso_selected_variables")

# 4. Gráficas: curva de validación cruzada y trayectorias de Lasso
df_cv <- tibble::tibble(
  log_lambda = log10(cv_lasso$lambda),
  rmse       = sqrt(cv_lasso$cvm),
  rmse_lo    = sqrt(cv_lasso$cvlo),
  rmse_hi    = sqrt(cv_lasso$cvup)
)

p_cv_lasso <- ggplot(df_cv, aes(x = log_lambda, y = rmse)) +
  geom_ribbon(aes(ymin = rmse_lo, ymax = rmse_hi), fill = "#2B5C8F", alpha = 0.2) +
  geom_line(color = "#1F4E78", linewidth = 0.9) +
  geom_vline(xintercept = log10(cv_lasso$lambda.min), linetype = "dashed", color = "#B83A2D", linewidth = 0.8) +
  geom_vline(xintercept = log10(cv_lasso$lambda.1se), linetype = "dotted", color = "#111827", linewidth = 0.8) +
  labs(
    title    = "Regularización Lasso: Selección de λ mediante 5-Fold CV",
    subtitle = sprintf("Roja: λ.min = %.1f | Negra: λ.1se = %.1f", cv_lasso$lambda.min, cv_lasso$lambda.1se),
    x        = "log10(λ)",
    y        = "RMSE en validación cruzada (USD)"
  ) +
  theme_minimal()
save_figure_output(p_cv_lasso, "04_lasso_cv_curve.png", width = 8, height = 5)

beta_mat   <- as.matrix(cv_lasso$glmnet.fit$beta)
top10_vars <- intersect(dplyr::slice_head(coef_comp, n = 10)$term, rownames(beta_mat))

df_paths <- beta_mat[top10_vars, , drop = FALSE] |>
  as_tibble(rownames = "variable") |>
  tidyr::pivot_longer(-variable, names_to = "paso", values_to = "coeficiente") |>
  dplyr::mutate(log_lambda = log10(cv_lasso$glmnet.fit$lambda[as.integer(sub("^s", "", paso)) + 1L]))

p_paths <- ggplot(df_paths, aes(x = log_lambda, y = coeficiente, color = variable)) +
  geom_line(linewidth = 0.85) +
  geom_vline(xintercept = log10(cv_lasso$lambda.min), linetype = "dashed", color = "#B83A2D") +
  geom_vline(xintercept = log10(cv_lasso$lambda.1se), linetype = "dotted", color = "#111827") +
  labs(
    title    = "Trayectoria de contracción Lasso (L1) — Top 10 variables",
    subtitle = "Efecto de la penalización L1 sobre coeficientes estandarizados",
    x        = "log10(λ)",
    y        = "Coeficiente (USD por 1 DE)",
    color    = NULL
  ) +
  theme_minimal() +
  theme(legend.position = "bottom")
save_figure_output(p_paths, "04_lasso_coef_paths.png", width = 8.5, height = 5.5)

# 5. CV externa con selección interna de lambda. La métrica de cada pliegue
# externo no reutiliza la respuesta de ese pliegue para elegir la penalización.
reg_cv_results <- purrr::map2_dfr(
  cv_raw_folds$splits,
  cv_raw_folds$id,
  function(split_obj, fold_id) {
    fold_train <- rsample::analysis(split_obj)
    fold_val   <- rsample::assessment(split_obj)

    rec_fold <- recipes::prep(build_ames_recipe(fold_train), training = fold_train, retain = TRUE)
    tr_proc  <- recipes::bake(rec_fold, new_data = NULL)
    va_proc  <- recipes::bake(rec_fold, new_data = fold_val)

    cols_k <- setdiff(names(tr_proc), c(ID_COLS, TARGET_COL))
    x_tr   <- as.matrix(tr_proc[, cols_k, drop = FALSE])

    # Alinear columnas de validación con x_tr (0 si algún nivel falta en validación)
    va_mat_raw <- as.matrix(va_proc[, intersect(cols_k, names(va_proc)), drop = FALSE])
    x_va       <- matrix(0, nrow = nrow(va_proc), ncol = length(cols_k), dimnames = list(NULL, cols_k))
    x_va[, colnames(va_mat_raw)] <- va_mat_raw

    y_tr <- tr_proc[[TARGET_COL]]
    y_va <- va_proc[[TARGET_COL]]

    # La selección de lambda ocurre solo con el subconjunto exterior de análisis.
    fold_number <- as.integer(gsub("[^0-9]", "", fold_id))
    set.seed(PROJECT_SEED + fold_number)
    inner_folds <- rsample::vfold_cv(fold_train, v = 5, strata = dplyr::all_of(TARGET_COL))
    inner_foldid <- integer(nrow(fold_train))
    for (j in seq_along(inner_folds$splits)) {
      inner_foldid[rsample::complement(inner_folds$splits[[j]])] <- j
    }

    cv_ridge_inner <- glmnet::cv.glmnet(
      x_tr, y_tr, alpha = 0, foldid = inner_foldid,
      standardize = FALSE, type.measure = "mse"
    )
    cv_lasso_inner <- glmnet::cv.glmnet(
      x_tr, y_tr, alpha = 1, foldid = inner_foldid,
      standardize = FALSE, type.measure = "mse"
    )

    dplyr::bind_rows(
      compute_regression_metrics(y_va, as.numeric(predict(cv_ridge_inner, newx = x_va, s = "lambda.min"))) |>
        dplyr::mutate(model = "Ridge (lambda.min)", fold = fold_id, .before = 1),
      compute_regression_metrics(y_va, as.numeric(predict(cv_ridge_inner, newx = x_va, s = "lambda.1se"))) |>
        dplyr::mutate(model = "Ridge (lambda.1se)", fold = fold_id, .before = 1),
      compute_regression_metrics(y_va, as.numeric(predict(cv_lasso_inner, newx = x_va, s = "lambda.min"))) |>
        dplyr::mutate(model = "Lasso (lambda.min)", fold = fold_id, .before = 1),
      compute_regression_metrics(y_va, as.numeric(predict(cv_lasso_inner, newx = x_va, s = "lambda.1se"))) |>
        dplyr::mutate(model = "Lasso (lambda.1se)", fold = fold_id, .before = 1)
    )
  }
)
save_table_output(reg_cv_results, "04_regularization_cv5_metrics")

message(sprintf(
  "Etapa 4 completada: Lasso λ.min = %.1f (%d vars) | RMSE CV-5 = %.2f USD",
  cv_lasso$lambda.min,
  reg_lambdas$n_nonzero[reg_lambdas$model == "Lasso (L1)" & reg_lambdas$criterion == "lambda.min"],
  mean(reg_cv_results$rmse[reg_cv_results$model == "Lasso (lambda.min)"])
))
