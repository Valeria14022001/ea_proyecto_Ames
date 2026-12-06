# Etapa 2: Limpieza, preprocesamiento reproducible y prevención de fuga de datos

source(here::here("R", "utils.R"))

suppressPackageStartupMessages({
  library(recipes)
  library(rsample)
})

PROJECT_SEED <- 2026L
set.seed(PROJECT_SEED)

train_df <- load_raw_csv("data/raw/train.csv")
test_df  <- load_raw_csv("data/raw/test.csv")

stopifnot(TARGET_COL %in% names(train_df))
stopifnot(all(ID_COLS %in% names(train_df)))
stopifnot(all(ID_COLS %in% names(test_df)))

# MS SubClass viene codificado como número, pero representa categoría tipológica
FACTOR_EXTRA_COLS <- c("MS SubClass")

# Preparación previa mínima de tipos (sin estimar parámetros estadísticos)
prepare_base_types <- function(df) {
  df |>
    dplyr::mutate(
      dplyr::across(dplyr::any_of(FACTOR_EXTRA_COLS), as.character),
      dplyr::across(where(is.character) & !dplyr::any_of(ID_COLS), as.factor)
    )
}

train_typed <- prepare_base_types(train_df)
test_typed  <- prepare_base_types(test_df)

# Definición de receta reproducible (sin fuga de información)
build_ames_recipe <- function(df) {
  recipes::recipe(SalePrice ~ ., data = df) |>
    # Excluir identificadores de la matriz de diseño manteniendo trazabilidad
    recipes::update_role(dplyr::all_of(ID_COLS), new_role = "id") |>
    # Imputación de NA estructurales (reglas de dominio de Ames Housing)
    recipes::step_mutate(
      dplyr::across(
        dplyr::any_of(STRUCTURAL_CAT_COLS),
        ~ {
          val <- as.character(.x)
          factor(dplyr::if_else(is.na(val), "None", val))
        }
      ),
      dplyr::across(
        dplyr::any_of(STRUCTURAL_NUM_COLS),
        ~ dplyr::if_else(is.na(.x), 0, as.numeric(.x))
      )
    ) |>
    # Imputación de faltantes reales (estimada solo en train vía prep())
    recipes::step_impute_median(recipes::all_numeric_predictors(), -recipes::has_role("id")) |>
    recipes::step_impute_mode(recipes::all_nominal_predictors(), -recipes::has_role("id")) |>
    # Protección frente a categorías raras o niveles nuevos en test.csv
    recipes::step_novel(recipes::all_nominal_predictors(), -recipes::has_role("id")) |>
    recipes::step_other(
      recipes::all_nominal_predictors(),
      -recipes::has_role("id"),
      threshold = 0.01,
      other = "Other"
    ) |>
    recipes::step_unknown(recipes::all_nominal_predictors(), -recipes::has_role("id"), new_level = "Unknown") |>
    # Codificación dummy con categoría de referencia, varianza cero y escalamiento
    recipes::step_dummy(
      recipes::all_nominal_predictors(),
      -recipes::has_role("id"),
      one_hot = FALSE
    ) |>
    recipes::step_zv(recipes::all_predictors(), -recipes::has_role("id")) |>
    recipes::step_normalize(recipes::all_numeric_predictors(), -recipes::has_role("id"))
}

# Ajuste EXCLUSIVO sobre train_typed (n = 2,197)
ames_recipe_spec <- build_ames_recipe(train_typed)
ames_recipe_prep <- recipes::prep(ames_recipe_spec, training = train_typed, retain = TRUE)

train_processed <- recipes::bake(ames_recipe_prep, new_data = NULL)
test_processed  <- recipes::bake(ames_recipe_prep, new_data = test_typed)

# Verificaciones de calidad y ausencia de fuga/nulos residuales
pred_cols_train <- setdiff(names(train_processed), c(ID_COLS, TARGET_COL))
pred_cols_test  <- setdiff(names(test_processed), ID_COLS)

na_pred_train <- sum(is.na(train_processed[, pred_cols_train, drop = FALSE]))
na_pred_test  <- sum(is.na(test_processed[, pred_cols_test, drop = FALSE]))
na_target_tr  <- sum(is.na(train_processed[[TARGET_COL]]))

stopifnot(na_pred_train == 0L)
stopifnot(na_pred_test == 0L)
stopifnot(na_target_tr == 0L)
stopifnot(setequal(pred_cols_train, pred_cols_test))

# Partición estratificada de 5 pliegues (5-fold CV) compartida para modelado
cv_folds_5 <- rsample::vfold_cv(
  train_processed,
  v = 5,
  strata = dplyr::all_of(TARGET_COL)
)

# Guardar resumen de verificación en results/tables/ (sin guardar .rds pesados)
prep_audit <- tibble::tibble(
  dataset = c("train_processed", "test_processed"),
  n_rows = c(nrow(train_processed), nrow(test_processed)),
  n_predictors = c(length(pred_cols_train), length(pred_cols_test)),
  na_in_predictors = c(na_pred_train, na_pred_test),
  seed_used = PROJECT_SEED,
  cv_folds = 5L
)
save_table_output(prep_audit, "02_preprocessing_audit")