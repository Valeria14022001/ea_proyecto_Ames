# Etapa 5: Evaluación conjunta fuera de muestra (test.csv + target.csv) y tabla maestra

source(here::here("R", "02_preprocessing.R"))

suppressPackageStartupMessages({
  library(glmnet)
})

# 1. Matrices de entrenamiento y partición fija de 5 pliegues (coherente con 03 y 04)
pred_cols <- setdiff(names(train_processed), c(ID_COLS, TARGET_COL))
X_train   <- as.matrix(train_processed[, pred_cols])
y_train   <- train_processed[[TARGET_COL]]

set.seed(PROJECT_SEED)
cv_raw_folds <- rsample::vfold_cv(train_typed, v = 5, strata = dplyr::all_of(TARGET_COL))

foldid <- integer(nrow(train_typed))
for (k in seq_along(cv_raw_folds$splits)) {
  foldid[rsample::complement(cv_raw_folds$splits[[k]])] <- k
}

# 2. Ajuste de modelos finales sobre entrenamiento (OLS, Ridge y Lasso)
ols_full <- stats::lm(SalePrice ~ ., data = train_processed |> dplyr::select(-dplyr::all_of(ID_COLS)))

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

# 3. Cruce estricto de test.csv con target.csv por Order (n = 733)
target_df <- load_raw_csv("data/raw/target.csv")
stopifnot(all(c("Order", TARGET_COL) %in% names(target_df)))

test_eval <- test_processed |>
  dplyr::inner_join(target_df |> dplyr::select(Order, dplyr::all_of(TARGET_COL)), by = "Order")

stopifnot(nrow(test_eval) == nrow(test_processed))
stopifnot(sum(is.na(test_eval[[TARGET_COL]])) == 0L)

X_test <- as.matrix(test_eval[, pred_cols])
y_test <- test_eval[[TARGET_COL]]

# 4. Predicciones y métricas en escala original (USD) sobre test
pred_ols       <- suppressWarnings(as.numeric(stats::predict(ols_full, newdata = test_eval)))
pred_ridge_min <- as.numeric(stats::predict(cv_ridge, newx = X_test, s = "lambda.min"))
pred_ridge_1se <- as.numeric(stats::predict(cv_ridge, newx = X_test, s = "lambda.1se"))
pred_lasso_min <- as.numeric(stats::predict(cv_lasso, newx = X_test, s = "lambda.min"))
pred_lasso_1se <- as.numeric(stats::predict(cv_lasso, newx = X_test, s = "lambda.1se"))

test_metrics <- dplyr::bind_rows(
  compute_regression_metrics(y_test, pred_ols)       |> dplyr::mutate(model = "OLS",                .before = 1),
  compute_regression_metrics(y_test, pred_ridge_min) |> dplyr::mutate(model = "Ridge (lambda.min)", .before = 1),
  compute_regression_metrics(y_test, pred_ridge_1se) |> dplyr::mutate(model = "Ridge (lambda.1se)", .before = 1),
  compute_regression_metrics(y_test, pred_lasso_min) |> dplyr::mutate(model = "Lasso (lambda.min)", .before = 1),
  compute_regression_metrics(y_test, pred_lasso_1se) |> dplyr::mutate(model = "Lasso (lambda.1se)", .before = 1)
) |>
  dplyr::rename(n_test = n, mae_test = mae, rmse_test = rmse, r2_test = r2)
save_table_output(test_metrics, "05_test_metrics")

# 5. Tabla maestra combinando CV-5 (si ya corriste 03 y 04) y evaluación en Test
ols_cv_file <- here::here("results", "tables", "03_ols_cv5_metrics.rds")
reg_cv_file <- here::here("results", "tables", "04_regularization_cv5_metrics.rds")

cv_list <- list()
if (file.exists(ols_cv_file)) cv_list <- c(cv_list, list(readRDS(ols_cv_file)))
if (file.exists(reg_cv_file)) cv_list <- c(cv_list, list(readRDS(reg_cv_file)))

if (length(cv_list) > 0L) {
  cv_summary <- dplyr::bind_rows(cv_list) |>
    dplyr::group_by(model) |>
    dplyr::summarise(
      mae_cv  = mean(mae, na.rm = TRUE),
      rmse_cv = mean(rmse, na.rm = TRUE),
      r2_cv   = mean(r2, na.rm = TRUE),
      .groups = "drop"
    )
  master_table <- dplyr::left_join(test_metrics, cv_summary, by = "model") |>
    dplyr::mutate(diff_rmse_test_vs_cv = rmse_test - rmse_cv) |>
    dplyr::arrange(rmse_test)
} else {
  master_table <- dplyr::arrange(test_metrics, rmse_test)
}
save_table_output(master_table, "05_master_comparison_table")

# 6. Gráfica: SalePrice real vs. predicho en Test (OLS vs. Lasso lambda.min)
df_plot <- tibble::tibble(
  SalePrice_real = y_test,
  OLS            = pred_ols,
  `Lasso (λ.min)` = pred_lasso_min
) |>
  tidyr::pivot_longer(-SalePrice_real, names_to = "modelo", values_to = "prediccion")

p_eval <- ggplot(df_plot, aes(x = SalePrice_real, y = prediccion, color = modelo)) +
  geom_point(alpha = 0.45, size = 1.6) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", color = "#111827", linewidth = 0.8) +
  scale_color_manual(values = c("OLS" = "#B83A2D", "Lasso (λ.min)" = "#1F4E78")) +
  labs(
    title    = "Evaluación en Test (n = 733): SalePrice real vs. predicho",
    subtitle = "Comparación en escala original (USD) respecto a la diagonal y = ŷ",
    x        = "SalePrice real (USD)",
    y        = "SalePrice predicho (USD)",
    color    = "Modelo"
  ) +
  theme_minimal() +
  theme(legend.position = "bottom")
save_figure_output(p_eval, "05_test_predicted_vs_actual.png", width = 8, height = 5)

best_row <- dplyr::slice_min(master_table, order_by = rmse_test, n = 1)
message(sprintf(
  "Etapa 5 completada: Mejor en Test -> %s | RMSE = %.2f USD | MAE = %.2f USD | R2 = %.4f",
  best_row$model, best_row$rmse_test, best_row$mae_test, best_row$r2_test
))