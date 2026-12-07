# Etapa 5: Validación (5-fold CV) y evaluación en Test (test.csv + target.csv)

source(here::here("R", "02_preprocessing.R"))

suppressPackageStartupMessages({
  library(glmnet)
})

# Métricas en escala original (USD)
calc_metrics_usd <- function(y_true, y_pred) {
  err <- y_true - y_pred
  tibble::tibble(
    n    = length(y_true),
    mae  = mean(abs(err)),
    rmse = sqrt(mean(err^2)),
    r2   = 1 - sum(err^2) / sum((y_true - mean(y_true))^2)
  )
}

# 1. Partición fija de 5 pliegues (compartida con OLS y Regularización)
pred_cols <- setdiff(names(train_processed), c(ID_COLS, TARGET_COL))
X_train   <- as.matrix(train_processed[, pred_cols])
y_train   <- train_processed[[TARGET_COL]]

set.seed(PROJECT_SEED)
cv_folds <- rsample::vfold_cv(train_typed, v = 5, strata = dplyr::all_of(TARGET_COL))

foldid <- integer(nrow(train_typed))
for (k in seq_along(cv_folds$splits)) {
  foldid[rsample::complement(cv_folds$splits[[k]])] <- k
}

# 2. Validación cruzada de 5 pliegues sin fuga (receta ajustada por pliegue)
cv_by_fold <- purrr::map2_dfr(
  cv_folds$splits,
  cv_folds$id,
  function(split_obj, fold_id) {
    fold_train <- rsample::analysis(split_obj)
    fold_val   <- rsample::assessment(split_obj)

    rec_k <- recipes::prep(build_ames_recipe(fold_train), training = fold_train, retain = TRUE)
    tr_k  <- recipes::bake(rec_k, new_data = NULL)
    va_k  <- recipes::bake(rec_k, new_data = fold_val)

    cols_k <- setdiff(names(tr_k), c(ID_COLS, TARGET_COL))
    x_tr   <- as.matrix(tr_k[, cols_k, drop = FALSE])

    va_raw <- as.matrix(va_k[, intersect(cols_k, names(va_k)), drop = FALSE])
    x_va   <- matrix(0, nrow = nrow(va_k), ncol = length(cols_k), dimnames = list(NULL, cols_k))
    x_va[, colnames(va_raw)] <- va_raw

    y_tr <- tr_k[[TARGET_COL]]
    y_va <- va_k[[TARGET_COL]]

    fit_ols   <- stats::lm(SalePrice ~ ., data = tr_k |> dplyr::select(-dplyr::all_of(ID_COLS)))
    fit_ridge <- glmnet::glmnet(x_tr, y_tr, alpha = 0, standardize = FALSE)
    fit_lasso <- glmnet::glmnet(x_tr, y_tr, alpha = 1, standardize = FALSE)

    p_ols       <- suppressWarnings(as.numeric(stats::predict(fit_ols, newdata = va_k)))
    p_ridge_min <- as.numeric(stats::predict(fit_ridge, newx = x_va, s = 10))
    p_lasso_min <- as.numeric(stats::predict(fit_lasso, newx = x_va, s = 10))

    dplyr::bind_rows(
      calc_metrics_usd(y_va, p_ols)       |> dplyr::mutate(model = "OLS",                fold = fold_id, .before = 1),
      calc_metrics_usd(y_va, p_ridge_min) |> dplyr::mutate(model = "Ridge (lambda.min)", fold = fold_id, .before = 1),
      calc_metrics_usd(y_va, p_lasso_min) |> dplyr::mutate(model = "Lasso (lambda.min)", fold = fold_id, .before = 1)
    )
  }
)

# Ajuste de cv.glmnet con foldid para obtener lambda.min y lambda.1se exactos
set.seed(PROJECT_SEED)
cv_ridge <- glmnet::cv.glmnet(x = X_train, y = y_train, alpha = 0, foldid = foldid, standardize = FALSE, type.measure = "mse")
set.seed(PROJECT_SEED)
cv_lasso <- glmnet::cv.glmnet(x = X_train, y = y_train, alpha = 1, foldid = foldid, standardize = FALSE, type.measure = "mse")

# Recalcular CV-5 con lambda.min y lambda.1se reales de cada familia
cv_by_fold <- purrr::map2_dfr(
  cv_folds$splits,
  cv_folds$id,
  function(split_obj, fold_id) {
    fold_train <- rsample::analysis(split_obj)
    fold_val   <- rsample::assessment(split_obj)

    rec_k <- recipes::prep(build_ames_recipe(fold_train), training = fold_train, retain = TRUE)
    tr_k  <- recipes::bake(rec_k, new_data = NULL)
    va_k  <- recipes::bake(rec_k, new_data = fold_val)

    cols_k <- setdiff(names(tr_k), c(ID_COLS, TARGET_COL))
    x_tr   <- as.matrix(tr_k[, cols_k, drop = FALSE])

    va_raw <- as.matrix(va_k[, intersect(cols_k, names(va_k)), drop = FALSE])
    x_va   <- matrix(0, nrow = nrow(va_k), ncol = length(cols_k), dimnames = list(NULL, cols_k))
    x_va[, colnames(va_raw)] <- va_raw

    y_tr <- tr_k[[TARGET_COL]]
    y_va <- va_k[[TARGET_COL]]

    fit_ols   <- stats::lm(SalePrice ~ ., data = tr_k |> dplyr::select(-dplyr::all_of(ID_COLS)))
    fit_ridge <- glmnet::glmnet(x_tr, y_tr, alpha = 0, standardize = FALSE)
    fit_lasso <- glmnet::glmnet(x_tr, y_tr, alpha = 1, standardize = FALSE)

    dplyr::bind_rows(
      calc_metrics_usd(y_va, suppressWarnings(as.numeric(predict(fit_ols, newdata = va_k)))) |>
        dplyr::mutate(model = "OLS", fold = fold_id, .before = 1),
      calc_metrics_usd(y_va, as.numeric(predict(fit_ridge, newx = x_va, s = cv_ridge$lambda.min))) |>
        dplyr::mutate(model = "Ridge (lambda.min)", fold = fold_id, .before = 1),
      calc_metrics_usd(y_va, as.numeric(predict(fit_ridge, newx = x_va, s = cv_ridge$lambda.1se))) |>
        dplyr::mutate(model = "Ridge (lambda.1se)", fold = fold_id, .before = 1),
      calc_metrics_usd(y_va, as.numeric(predict(fit_lasso, newx = x_va, s = cv_lasso$lambda.min))) |>
        dplyr::mutate(model = "Lasso (lambda.min)", fold = fold_id, .before = 1),
      calc_metrics_usd(y_va, as.numeric(predict(fit_lasso, newx = x_va, s = cv_lasso$lambda.1se))) |>
        dplyr::mutate(model = "Lasso (lambda.1se)", fold = fold_id, .before = 1)
    )
  }
)

cv_summary <- cv_by_fold |>
  dplyr::group_by(model) |>
  dplyr::summarise(
    mae_cv_mean  = mean(mae),
    mae_cv_sd    = stats::sd(mae),
    rmse_cv_mean = mean(rmse),
    rmse_cv_sd   = stats::sd(rmse),
    r2_cv_mean   = mean(r2),
    r2_cv_sd     = stats::sd(r2),
    .groups      = "drop"
  )
save_table_output(cv_summary, "05_cv5_summary_metrics")

# 3. Evaluación definitiva fuera de muestra: test.csv + target.csv por Order
ols_full  <- stats::lm(SalePrice ~ ., data = train_processed |> dplyr::select(-dplyr::all_of(ID_COLS)))
target_df <- load_raw_csv("data/raw/target.csv")

test_eval <- test_processed |>
  dplyr::inner_join(target_df |> dplyr::select(Order, dplyr::all_of(TARGET_COL)), by = "Order")

X_test <- as.matrix(test_eval[, pred_cols])
y_test <- test_eval[[TARGET_COL]]

test_summary <- dplyr::bind_rows(
  calc_metrics_usd(y_test, suppressWarnings(as.numeric(predict(ols_full, newdata = test_eval)))) |>
    dplyr::mutate(model = "OLS", .before = 1),
  calc_metrics_usd(y_test, as.numeric(predict(cv_ridge, newx = X_test, s = "lambda.min"))) |>
    dplyr::mutate(model = "Ridge (lambda.min)", .before = 1),
  calc_metrics_usd(y_test, as.numeric(predict(cv_ridge, newx = X_test, s = "lambda.1se"))) |>
    dplyr::mutate(model = "Ridge (lambda.1se)", .before = 1),
  calc_metrics_usd(y_test, as.numeric(predict(cv_lasso, newx = X_test, s = "lambda.min"))) |>
    dplyr::mutate(model = "Lasso (lambda.min)", .before = 1),
  calc_metrics_usd(y_test, as.numeric(predict(cv_lasso, newx = X_test, s = "lambda.1se"))) |>
    dplyr::mutate(model = "Lasso (lambda.1se)", .before = 1)
) |>
  dplyr::rename(n_test = n, mae_test = mae, rmse_test = rmse, r2_test = r2)
save_table_output(test_summary, "05_test_metrics")

# 4. Tabla comparativa unificada (CV-5 media/DE + Test) e impresión en consola
comparison_table <- dplyr::left_join(cv_summary, test_summary, by = "model") |>
  dplyr::arrange(rmse_test)
save_table_output(comparison_table, "05_evaluation_comparison")

cat("\n--- RESUMEN 5-FOLD CV (MEDIA +- DE, USD) ---\n")
print(cv_summary, n = Inf, digits = 4)

cat("\n--- EVALUACION EN TEST (n = 733, USD) ---\n")
print(test_summary, n = Inf, digits = 4)

cat("\n--- TABLA COMPARATIVA FINAL (ORDENADA POR RMSE TEST) ---\n")
print(comparison_table, n = Inf, digits = 4)

# 5. Gráfica Real vs. Predicho en Test (OLS vs. Lasso lambda.min)
p_test <- ggplot(
  tibble::tibble(
    SalePrice_real = y_test,
    OLS            = suppressWarnings(as.numeric(predict(ols_full, newdata = test_eval))),
    `Lasso (λ.min)` = as.numeric(predict(cv_lasso, newx = X_test, s = "lambda.min"))
  ) |> tidyr::pivot_longer(-SalePrice_real, names_to = "modelo", values_to = "prediccion"),
  aes(x = SalePrice_real, y = prediccion, color = modelo)
) +
  geom_point(alpha = 0.45, size = 1.6) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", color = "#111827", linewidth = 0.8) +
  scale_color_manual(values = c("OLS" = "#B83A2D", "Lasso (λ.min)" = "#1F4E78")) +
  labs(
    title    = "Evaluación en Test (n = 733): SalePrice real vs. predicho",
    subtitle = "Escala original (USD) comparando OLS y Lasso (λ.min)",
    x        = "SalePrice real (USD)",
    y        = "SalePrice predicho (USD)",
    color    = "Modelo"
  ) +
  theme_minimal() +
  theme(legend.position = "bottom")
save_figure_output(p_test, "05_test_predicted_vs_actual.png", width = 8, height = 5)