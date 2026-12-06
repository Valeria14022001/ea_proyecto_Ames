# Etapa 3: Regresión lineal múltiple (OLS), inferencia, diagnóstico de residuos y VIF

source(here::here("R", "02_preprocessing.R"))

suppressPackageStartupMessages({
  library(broom)
  library(car)
})

# Matriz de modelado de entrenamiento (excluyendo Order y PID)
ols_train_data <- train_processed |>
  dplyr::select(-dplyr::all_of(ID_COLS))

# Ajuste del modelo de Regresión Lineal Múltiple (OLS)
ols_fit <- stats::lm(SalePrice ~ ., data = ols_train_data)

# Resumen global del modelo (R2, R2 ajustado, estadístico F, sigma)
ols_glance <- broom::glance(ols_fit) |>
  dplyr::mutate(
    n_obs = stats::nobs(ols_fit),
    n_coefs_total = length(stats::coef(ols_fit)),
    n_coefs_aliased = sum(is.na(stats::coef(ols_fit)))
  )
save_table_output(ols_glance, "03_ols_model_summary")

# Tabla de coeficientes, errores estándar, p-valores e IC al 95%
# Nota: Los coeficientes están en escala estandarizada de predictores (USD por 1 DE)
ols_coefs <- broom::tidy(ols_fit, conf.int = TRUE, conf.level = 0.95) |>
  dplyr::mutate(
    is_aliased = is.na(estimate),
    abs_t = abs(statistic)
  ) |>
  dplyr::arrange(dplyr::desc(abs_t))
save_table_output(ols_coefs, "03_ols_coefficients")

# Evaluación de multicolinealidad mediante VIF (Factor de Inflación de la Varianza)
# Si existen variables con dependencia lineal exacta (coeficientes NA), las documentamos
# y ajustamos un modelo auxiliar sin columnas aliadas para poder calcular car::vif().
aliased_terms <- names(stats::coef(ols_fit))[is.na(stats::coef(ols_fit))]

if (length(aliased_terms) > 0) {
  message(sprintf(
    "Aviso OLS: Se detectaron %d términos linealmente dependientes (alias): %s",
    length(aliased_terms),
    paste(aliased_terms, collapse = ", ")
  ))
  valid_predictors <- setdiff(names(ols_train_data), c(TARGET_COL, gsub("`", "", aliased_terms)))
  ols_vif_formula <- stats::as.formula(
    paste(TARGET_COL, "~", paste(sprintf("`%s`", valid_predictors), collapse = " + "))
  )
  ols_fit_full_rank <- stats::lm(ols_vif_formula, data = ols_train_data)
} else {
  ols_fit_full_rank <- ols_fit
}

vif_raw <- car::vif(ols_fit_full_rank)

# car::vif() devuelve un vector si todos los términos tienen 1 gl, o una matriz si hay >1 gl
if (is.matrix(vif_raw)) {
  vif_table <- tibble::tibble(
    term = rownames(vif_raw),
    gvif = vif_raw[, "GVIF"],
    df = vif_raw[, "Df"],
    vif_comparable = vif_raw[, "GVIF^(1/(2*Df))"]^2
  ) |>
    dplyr::arrange(dplyr::desc(vif_comparable))
} else {
  vif_table <- tibble::tibble(
    term = names(vif_raw),
    vif = as.numeric(vif_raw),
    multicollinearity_flag = dplyr::case_when(
      vif >= 10 ~ "Severa (VIF >= 10)",
      vif >= 5  ~ "Moderada-Alta (5 <= VIF < 10)",
      TRUE      ~ "Aceptable (VIF < 5)"
    )
  ) |>
    dplyr::arrange(dplyr::desc(vif))
}
save_table_output(vif_table, "03_ols_vif")

# Diagnóstico de residuos y observaciones influyentes
ols_aug <- broom::augment(ols_fit, data = ols_train_data) |>
  dplyr::mutate(
    obs_index = dplyr::row_number(),
    Order = train_processed$Order
  )

# Resumen de diagnósticos extremos (Distancia de Cook > 4/n y residuos estandarizados)
cook_threshold <- 4 / nrow(ols_aug)
influential_obs <- ols_aug |>
  dplyr::filter(.cooksd > cook_threshold | abs(.std.resid) > 3) |>
  dplyr::select(Order, SalePrice, .fitted, .resid, .std.resid, .hat, .cooksd) |>
  dplyr::arrange(dplyr::desc(.cooksd))
save_table_output(influential_obs, "03_ols_influential_observations")

# Gráfica: Residuos vs. Valores Ajustados (linealidad y homocedasticidad)
p_resid_fitted <- ggplot(ols_aug, aes(x = .fitted, y = .resid)) +
  geom_point(alpha = 0.4, color = "#1F4E78", size = 1.5) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "#B83A2D", linewidth = 0.8) +
  geom_smooth(method = "loess", formula = y ~ x, se = FALSE, color = "#D97706", linewidth = 0.8) +
  labs(
    title = "Diagnóstico OLS: Residuos vs. Valores Ajustados",
    subtitle = "Evaluación visual de linealidad y homocedasticidad en train.csv",
    x = "Valores ajustados (USD)",
    y = "Residuos (USD)"
  ) +
  theme_minimal()
save_figure_output(p_resid_fitted, "03_ols_residuals_vs_fitted.png", width = 8, height = 5)

# Gráfica: Q-Q Normal de residuos estandarizados
p_qq <- ggplot(ols_aug, aes(sample = .std.resid)) +
  stat_qq(alpha = 0.45, color = "#1F4E78", size = 1.5) +
  stat_qq_line(color = "#B83A2D", linewidth = 0.8) +
  labs(
    title = "Diagnóstico OLS: Gráfico Q-Q de Residuos Estandarizados",
    subtitle = "Evaluación de normalidad y comportamiento en colas",
    x = "Cuantiles teóricos normales",
    y = "Residuos estandarizados"
  ) +
  theme_minimal()
save_figure_output(p_qq, "03_ols_qq_plot.png", width = 7, height = 5)

# Gráfica: Distancia de Cook por observación
p_cook <- ggplot(ols_aug, aes(x = obs_index, y = .cooksd)) +
  geom_segment(aes(xend = obs_index, yend = 0), color = "#4A5568", alpha = 0.6) +
  geom_hline(yintercept = cook_threshold, linetype = "dashed", color = "#B83A2D", linewidth = 0.8) +
  labs(
    title = "Diagnóstico OLS: Distancia de Cook",
    subtitle = sprintf("Línea punteada: umbral de referencia 4/n = %.5f", cook_threshold),
    x = "Índice de observación en train.csv",
    y = "Distancia de Cook"
  ) +
  theme_minimal()
save_figure_output(p_cook, "03_ols_cooks_distance.png", width = 8, height = 4.5)

# Validación cruzada de 5 particiones (usando exactamente cv_folds_5)
# Nota metodológica: Para evitar fuga dentro de CV, ajustamos la receta en cada
# pliegue de análisis (training del fold) y evaluamos en su pliegue de validación.
cv_raw_folds <- rsample::vfold_cv(train_typed, v = 5, strata = dplyr::all_of(TARGET_COL))

ols_cv_results <- purrr::map2_dfr(
  cv_raw_folds$splits,
  cv_raw_folds$id,
  function(split_obj, fold_id) {
    fold_train <- rsample::analysis(split_obj)
    fold_val   <- rsample::assessment(split_obj)

    rec_fold <- recipes::prep(build_ames_recipe(fold_train), training = fold_train, retain = TRUE)
    x_tr     <- recipes::bake(rec_fold, new_data = NULL) |> dplyr::select(-dplyr::all_of(ID_COLS))
    x_va     <- recipes::bake(rec_fold, new_data = fold_val) |> dplyr::select(-dplyr::all_of(ID_COLS))

    fit_fold <- stats::lm(SalePrice ~ ., data = x_tr)
    preds    <- suppressWarnings(as.numeric(stats::predict(fit_fold, newdata = x_va)))

    compute_regression_metrics(truth = x_va[[TARGET_COL]], estimate = preds) |>
      dplyr::mutate(model = "OLS", fold = fold_id, .before = 1)
  }
)
save_table_output(ols_cv_results, "03_ols_cv5_metrics")

message(sprintf(
  "Etapa 3 (OLS) completada: R2 entren. = %.4f | RMSE CV-5 promedio = %.2f USD",
  ols_glance$r.squared,
  mean(ols_cv_results$rmse)
))