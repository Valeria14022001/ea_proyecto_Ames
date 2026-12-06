# Funciones auxiliares compartidas para el proyecto Ames Housing (Estadística Avanzada)

suppressPackageStartupMessages({
  library(tidyverse)
  library(here)
})

# Columnas de identificación que se conservan para trazabilidad/unión,
# pero nunca entran como variables explicativas en los modelos.
ID_COLS <- c("Order", "PID")
TARGET_COL <- "SalePrice"

#' Verifica que un archivo exista antes de leerlo
#' @param path Ruta relativa o construida con here::here()
assert_file_exists <- function(path) {
  if (!file.exists(path)) {
    stop(paste0("Archivo requerido no encontrado: ", path), call. = FALSE)
  }
  invisible(TRUE)
}

#' Carga un CSV de datos respetando los nombres originales de columna
#' @param rel_path Ruta relativa desde la raíz del proyecto (ej. "data/raw/train.csv")
load_raw_csv <- function(rel_path) {
  full_path <- here::here(rel_path)
  assert_file_exists(full_path)
  readr::read_csv(full_path, show_col_types = FALSE)
}

#' Calcula MAE, RMSE y R2 en la escala original de la variable objetivo
#' @param truth Vector numérico con valores reales de SalePrice (USD)
#' @param estimate Vector numérico con predicciones en escala original (USD)
compute_regression_metrics <- function(truth, estimate) {
  stopifnot(length(truth) == length(estimate))
  valid <- !is.na(truth) & !is.na(estimate)
  y <- truth[valid]
  yhat <- estimate[valid]

  err <- y - yhat
  mae <- mean(abs(err))
  rmse <- sqrt(mean(err^2))

  ss_res <- sum(err^2)
  ss_tot <- sum((y - mean(y))^2)
  r2 <- if (ss_tot > 0) 1 - (ss_res / ss_tot) else NA_real_

  tibble::tibble(
    n = length(y),
    mae = mae,
    rmse = rmse,
    r2 = r2
  )
}

#' Guarda una tabla en results/tables/ en formato CSV y RDS
#' @param df Data frame o tibble a guardar
#' @param base_name Nombre base sin extensión (ej. "resumen_saleprice")
save_table_output <- function(df, base_name) {
  out_dir <- here::here("results", "tables")
  dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
  readr::write_csv(df, file.path(out_dir, paste0(base_name, ".csv")))
  saveRDS(df, file.path(out_dir, paste0(base_name, ".rds")))
  invisible(df)
}

#' Guarda una gráfica de ggplot2 en results/figures/
#' @param plot Objeto ggplot
#' @param filename Nombre de archivo (ej. "01_saleprice_hist.png")
#' @param width Ancho en pulgadas
#' @param height Alto en pulgadas
save_figure_output <- function(plot, filename, width = 8, height = 5) {
  out_dir <- here::here("results", "figures")
  dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
  ggplot2::ggsave(
    filename = file.path(out_dir, filename),
    plot = plot,
    width = width,
    height = height,
    dpi = 300
  )
  invisible(plot)
}


# NA estructural: la vivienda no tiene la característica
# NA -> "None"
STRUCTURAL_CAT_COLS <- c(
  "Alley", "Mas Vnr Type", "Bsmt Qual", "Bsmt Cond", "Bsmt Exposure",
  "BsmtFin Type 1", "BsmtFin Type 2", "Fireplace Qu", "Garage Type",
  "Garage Finish", "Garage Qual", "Garage Cond", "Pool QC", "Fence", "Misc Feature"
)

# NA -> 0
STRUCTURAL_NUM_COLS <- c(
  "Mas Vnr Area", "BsmtFin SF 1", "BsmtFin SF 2", "Bsmt Unf SF", "Total Bsmt SF",
  "Bsmt Full Bath", "Bsmt Half Bath", "Garage Yr Blt", "Garage Cars", "Garage Area"
)