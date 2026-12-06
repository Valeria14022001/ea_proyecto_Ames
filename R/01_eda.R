# ==============================================================================
# R/01_eda.R
# Etapa 1: Comprensión y exploración de datos (train.csv y test.csv)
# Responsables: Integrante A (univariado / NA) e Integrante B (correlaciones / outliers)
# ==============================================================================

source(here::here("R", "utils.R"))

# 1. Lectura de datos originales (sin alterar data/raw/)
train_df <- load_raw_csv("data/raw/train.csv")
test_df  <- load_raw_csv("data/raw/test.csv")

stopifnot(TARGET_COL %in% names(train_df))
stopifnot(all(ID_COLS %in% names(train_df)))
stopifnot(all(ID_COLS %in% names(test_df)))

message(sprintf("Dimensiones train.csv: %d filas x %d columnas", nrow(train_df), ncol(train_df)))
message(sprintf("Dimensiones test.csv:  %d filas x %d columnas", nrow(test_df), ncol(test_df)))
message(sprintf("Filas duplicadas exactas en train.csv: %d", sum(duplicated(train_df))))

# 2. Resumen de SalePrice en escala original (USD) sobre train.csv
sale_price <- train_df[[TARGET_COL]]
mean_sp <- mean(sale_price, na.rm = TRUE)
sd_sp   <- sd(sale_price, na.rm = TRUE)
skew_sp <- mean(((sale_price - mean_sp) / sd_sp)^3, na.rm = TRUE)

saleprice_summary <- tibble::tibble(
  n = sum(!is.na(sale_price)),
  n_na = sum(is.na(sale_price)),
  mean_usd = mean_sp,
  sd_usd = sd_sp,
  median_usd = median(sale_price, na.rm = TRUE),
  iqr_usd = IQR(sale_price, na.rm = TRUE),
  min_usd = min(sale_price, na.rm = TRUE),
  max_usd = max(sale_price, na.rm = TRUE),
  skewness = skew_sp
)
save_table_output(saleprice_summary, "01_saleprice_summary")

# 3. Auditoría de valores faltantes por columna en train.csv
# [A] Se eliminó la coma final y la línea n_na_test con error (falla en R >= 4.2);
#     n_na_test se calcula de forma explícita justo debajo.
na_summary <- tibble::tibble(
  variable = names(train_df),
  role = dplyr::case_when(
    variable %in% ID_COLS ~ "id",
    variable == TARGET_COL ~ "target",
    TRUE ~ "predictor"
  ),
  r_type = purrr::map_chr(train_df, ~ paste(class(.x), collapse = ",")),
  n_na_train = purrr::map_int(train_df, ~ sum(is.na(.x))),
  pct_na_train = round(100 * n_na_train / nrow(train_df), 2)
)

na_summary$n_na_test <- purrr::map_int(na_summary$variable, function(col_nm) {
  if (col_nm %in% names(test_df)) sum(is.na(test_df[[col_nm]])) else NA_integer_
})

# [A] Clasificación del NA: estructural (la vivienda no tiene la característica)
#     vs. faltante real (se imputa). Usa las listas de utils.R, las mismas de 02.
na_summary <- na_summary |>
  dplyr::mutate(
    na_type = dplyr::case_when(
      n_na_train == 0 ~ "sin NA",
      variable %in% c(STRUCTURAL_CAT_COLS, STRUCTURAL_NUM_COLS) ~ "estructural (no tiene la característica)",
      TRUE ~ "faltante real (se imputa)"
    )
  )

na_summary <- dplyr::arrange(na_summary, dplyr::desc(n_na_train), variable)
save_table_output(na_summary, "01_missing_values_summary")

# 4. Correlaciones numéricas con SalePrice (excluyendo identificadores)
num_cols <- setdiff(names(dplyr::select(train_df, where(is.numeric))), c(ID_COLS, TARGET_COL))
cor_with_price <- purrr::map_dbl(num_cols, function(col_nm) {
  suppressWarnings(cor(train_df[[col_nm]], train_df[[TARGET_COL]], use = "complete.obs"))
})

cor_table <- tibble::tibble(
  variable = num_cols,
  corr_saleprice = cor_with_price,
  abs_corr = abs(cor_with_price)
) |>
  dplyr::arrange(dplyr::desc(abs_corr))
save_table_output(cor_table, "01_numeric_correlations_saleprice")

# 5. Gráficas descriptivas clave
p_hist <- ggplot(train_df, aes(x = .data[[TARGET_COL]])) +
  geom_histogram(bins = 35, fill = "#2B5C8F", color = "white", alpha = 0.9) +
  labs(
    title = "Distribución de SalePrice en train.csv (n = 2,197)",
    subtitle = "Escala original en dólares estadounidenses (USD)",
    x = "SalePrice (USD)",
    y = "Frecuencia"
  ) +
  theme_minimal()
save_figure_output(p_hist, "01_saleprice_histogram.png", width = 8, height = 5)

# [A] Las barras se colorean por tipo de NA para cumplir lo que dice el subtítulo
p_na <- na_summary |>
  dplyr::filter(n_na_train > 0) |>
  dplyr::slice_head(n = 20) |>
  ggplot(aes(x = reorder(variable, pct_na_train), y = pct_na_train, fill = na_type)) +
  geom_col(alpha = 0.9) +
  coord_flip() +
  scale_fill_manual(values = c(
    "estructural (no tiene la característica)" = "#C05621",
    "faltante real (se imputa)"                = "#2B6CB0"
  )) +
  labs(
    title = "Top 20 variables con valores faltantes en train.csv",
    subtitle = "Ausencia estructural de característica vs. dato faltante real",
    x = "Variable",
    y = "Porcentaje de NA (%)",
    fill = "Tipo de NA"
  ) +
  theme_minimal() +
  theme(legend.position = "bottom")
save_figure_output(p_na, "01_top20_missing_train.png", width = 8, height = 5.5)

p_scatter <- ggplot(train_df, aes(x = .data[["Gr Liv Area"]], y = .data[[TARGET_COL]])) +
  geom_point(alpha = 0.45, color = "#1F4E78", size = 1.6) +
  geom_smooth(method = "lm", se = FALSE, color = "#B83A2D", linewidth = 0.9) +
  labs(
    title = "Área habitable (Gr Liv Area) vs. SalePrice en train.csv",
    subtitle = "Identificación visual de relación lineal y posibles observaciones atípicas",
    x = "Gr Liv Area (pies cuadrados)",
    y = "SalePrice (USD)"
  ) +
  theme_minimal()
save_figure_output(p_scatter, "01_gr_liv_area_vs_saleprice.png", width = 8, height = 5)

message("Etapa 1 (EDA) completada. Tablas y figuras guardadas en results/.")