# ==============================================================================
# Etapa 1: Comprensión y Exploración de Datos (R/01_eda.R)
# Proyecto: Predicción y análisis de SalePrice (Ames Housing)
# Alineado con diccionario_de_variables.md
# ==============================================================================

suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
  library(tidyr)
  library(ggplot2)
  library(corrplot)
})

# ------------------------------------------------------------------------------
# 0. Configuración de rutas y directorios de salida
# ------------------------------------------------------------------------------
data_dir <- "../data/raw"
fig_dir  <- file.path("results", "figures")
tab_dir  <- file.path("results", "tables")

dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(tab_dir, recursive = TRUE, showWarnings = FALSE)

# Grupos funcionales según diccionario_de_variables.md
grupos_diccionario <- list(
  A_Superficie_Dimensiones = c(
    "Gr Liv Area", "Total Bsmt SF", "1st Flr SF", "2nd Flr SF",
    "Low Qual Fin SF", "BsmtFin SF 1", "BsmtFin SF 2", "Bsmt Unf SF",
    "Lot Area", "Lot Frontage", "Garage Area", "Mas Vnr Area",
    "Wood Deck SF", "Open Porch SF", "Enclosed Porch", "3Ssn Porch",
    "Screen Porch", "Pool Area", "Misc Val"
  ),
  B_Calidad_Condicion = c(
    "Overall Qual", "Overall Cond", "Exter Qual", "Exter Cond",
    "Bsmt Qual", "Bsmt Cond", "Bsmt Exposure", "BsmtFin Type 1",
    "BsmtFin Type 2", "Heating QC", "Kitchen Qual", "Fireplace Qu",
    "Garage Finish", "Garage Qual", "Garage Cond", "Pool QC",
    "Fence", "Functional", "Paved Drive"
  ),
  C_Capacidad_Conteos_Antiguedad = c(
    "Year Built", "Year Remod/Add", "Garage Yr Blt", "Bedroom AbvGr",
    "Kitchen AbvGr", "Full Bath", "Half Bath", "Bsmt Full Bath",
    "Bsmt Half Bath", "TotRms AbvGrd", "Fireplaces", "Garage Cars",
    "Mo Sold", "Yr Sold"
  ),
  D_Ubicacion_Tipologia_Construccion = c(
    "Neighborhood", "MS SubClass", "MS Zoning", "Street", "Alley",
    "Lot Shape", "Land Contour", "Lot Config", "Land Slope", "Utilities",
    "Condition 1", "Condition 2", "Bldg Type", "House Style",
    "Roof Style", "Roof Matl", "Exterior 1st", "Exterior 2nd",
    "Mas Vnr Type", "Foundation", "Heating", "Central Air",
    "Electrical", "Garage Type", "Misc Feature", "Sale Type",
    "Sale Condition"
  )
)

asignar_grupo <- function(col_name) {
  for (nm in names(grupos_diccionario)) {
    if (col_name %in% grupos_diccionario[[nm]]) return(nm)
  }
  "Otro / No clasificado"
}

# Variables donde NA suele representar ausencia de elemento/característica
na_ausencia_esperada <- c(
  "Alley", "Mas Vnr Type", "Bsmt Qual", "Bsmt Cond", "Bsmt Exposure",
  "BsmtFin Type 1", "BsmtFin Type 2", "Fireplace Qu", "Garage Type",
  "Garage Yr Blt", "Garage Finish", "Garage Qual", "Garage Cond",
  "Pool QC", "Fence", "Misc Feature"
)

# ------------------------------------------------------------------------------
# 1. Inspección estructural de los archivos CSV
# ------------------------------------------------------------------------------
train_df  <- read_csv(file.path(data_dir, "train.csv"), show_col_types = FALSE)
test_df   <- read_csv(file.path(data_dir, "test.csv"), show_col_types = FALSE)
target_df <- read_csv(file.path(data_dir, "target.csv"), show_col_types = FALSE)

cat("=== DIMENSIONES DE LOS CONJUNTOS ===\n")
cat(sprintf("train.csv : %d filas x %d columnas\n", nrow(train_df), ncol(train_df)))
cat(sprintf("test.csv  : %d filas x %d columnas\n", nrow(test_df), ncol(test_df)))
cat(sprintf("target.csv: %d filas x %d columnas\n", nrow(target_df), ncol(target_df)))

stopifnot(
  "SalePrice" %in% names(train_df),
  "Order" %in% names(test_df),
  "Order" %in% names(target_df)
)

cat(sprintf("¿Coincide exactamente el orden de 'Order' entre test y target?: %s\n",
            identical(test_df$Order, target_df$Order)))

explicativas <- setdiff(names(train_df), c("SalePrice", "Order", "PID"))
cat(sprintf("Total variables explicativas (sin Order/PID/SalePrice): %d\n", length(explicativas)))

# Verificar cobertura del diccionario frente a train_df
todas_dic <- unlist(grupos_diccionario, use.names = FALSE)
faltantes_en_dic <- setdiff(explicativas, todas_dic)
extras_en_dic    <- setdiff(todas_dic, explicativas)
if (length(faltantes_en_dic) > 0) {
  cat("Variables en train_df no listadas en grupos_diccionario:", paste(faltantes_en_dic, collapse = ", "), "\n")
}
if (length(extras_en_dic) > 0) {
  cat("Variables en grupos_diccionario no presentes en train_df:", paste(extras_en_dic, collapse = ", "), "\n")
}

# ------------------------------------------------------------------------------
# 2. Análisis univariado de SalePrice (USD) y patrones de NA
# ------------------------------------------------------------------------------
skewness_vec <- function(x) {
  x <- x[!is.na(x)]
  mean(((x - mean(x)) / sd(x))^3)
}

kurtosis_excess <- function(x) {
  x <- x[!is.na(x)]
  mean(((x - mean(x)) / sd(x))^4) - 3
}

sale_stats <- train_df %>%
  summarise(
    n_total         = n(),
    n_na            = sum(is.na(SalePrice)),
    media           = mean(SalePrice, na.rm = TRUE),
    mediana         = median(SalePrice, na.rm = TRUE),
    sd              = sd(SalePrice, na.rm = TRUE),
    iqr             = IQR(SalePrice, na.rm = TRUE),
    minimo          = min(SalePrice, na.rm = TRUE),
    maximo          = max(SalePrice, na.rm = TRUE),
    q25             = quantile(SalePrice, 0.25, na.rm = TRUE),
    q75             = quantile(SalePrice, 0.75, na.rm = TRUE),
    asimetria       = skewness_vec(SalePrice),
    curtosis_exceso = kurtosis_excess(SalePrice)
  )

cat("\n=== ESTADÍSTICOS DESCRIPTIVOS DE SalePrice (USD) ===\n")
print(sale_stats)
write_csv(sale_stats, file.path(tab_dir, "eda_saleprice_resumen.csv"))

p_saleprice <- ggplot(train_df, aes(x = SalePrice)) +
  geom_histogram(aes(y = after_stat(density)), bins = 35, fill = "#2C5E8A", color = "white", alpha = 0.85) +
  geom_density(linewidth = 1, color = "#D95F02") +
  geom_vline(aes(xintercept = mean(SalePrice)), color = "#1B9E77", linetype = "dashed", linewidth = 0.9) +
  geom_vline(aes(xintercept = median(SalePrice)), color = "#7570B3", linetype = "dotdash", linewidth = 0.9) +
  scale_x_continuous(labels = scales::dollar_format(prefix = "$", big.mark = ",", accuracy = 1)) +
  scale_y_continuous(labels = scales::scientific) +
  labs(
    title = "Distribución de SalePrice en train.csv",
    subtitle = sprintf(
      "Media: $%s (verde) | Mediana: $%s (morado) | Asimetría: %.2f",
      format(round(sale_stats$media), big.mark = ","),
      format(round(sale_stats$mediana), big.mark = ","),
      sale_stats$asimetria
    ),
    x = "Precio de venta (USD)",
    y = "Densidad"
  ) +
  theme_minimal(base_size = 12)

ggsave(file.path(fig_dir, "01_distribucion_saleprice.png"), p_saleprice, width = 8.5, height = 5, dpi = 300)

na_summary <- tibble(
  variable = explicativas,
  grupo_diccionario = sapply(explicativas, asignar_grupo),
  tipo_r = sapply(explicativas, function(col) class(train_df[[col]])[1]),
  tipo_na_interpretacion = ifelse(
    explicativas %in% na_ausencia_esperada,
    "Ausencia / sin característica (revisar en receta)",
    "Faltante real / por auditar"
  ),
  n_na = sapply(explicativas, function(col) sum(is.na(train_df[[col]]))),
  pct_na = round(100 * sapply(explicativas, function(col) mean(is.na(train_df[[col]]))), 2)
) %>%
  arrange(desc(n_na), variable)

cat("\n=== VARIABLES CON MAYOR PORCENTAJE DE NA (train.csv) ===\n")
print(head(na_summary, 25))
write_csv(na_summary, file.path(tab_dir, "eda_na_resumen.csv"))

na_positivos <- na_summary %>% filter(n_na > 0)

if (nrow(na_positivos) > 0) {
  p_na <- ggplot(na_positivos, aes(x = reorder(variable, pct_na), y = pct_na, fill = tipo_na_interpretacion)) +
    geom_col(width = 0.75) +
    geom_text(aes(label = sprintf("%.1f%% (%d)", pct_na, n_na)), hjust = -0.05, size = 3) +
    coord_flip() +
    expand_limits(y = max(na_positivos$pct_na) * 1.22) +
    scale_fill_manual(
      values = c(
        "Ausencia / sin característica (revisar en receta)" = "#3B6E8C",
        "Faltante real / por auditar" = "#D95F02"
      )
    ) +
    labs(
      title = "Porcentaje y conteo de valores faltantes (NA) por variable",
      subtitle = sprintf("Variables con al menos un NA en train.csv: %d de %d", nrow(na_positivos), length(explicativas)),
      x = NULL,
      y = "Porcentaje de NA (%)",
      fill = "Clasificación de NA"
    ) +
    theme_minimal(base_size = 11) +
    theme(legend.position = "bottom")

  ggsave(
    file.path(fig_dir, "02_patrones_na.png"),
    p_na,
    width = 9,
    height = max(5.5, 0.28 * nrow(na_positivos)),
    dpi = 300
  )
}

# ------------------------------------------------------------------------------
# 3. Análisis bivariado: correlaciones, multicolinealidad y Gr Liv Area
# ------------------------------------------------------------------------------
num_cols <- train_df %>%
  select(where(is.numeric), -any_of(c("Order", "PID")))

cor_saleprice <- tibble(
  variable = setdiff(names(num_cols), "SalePrice"),
  grupo_diccionario = sapply(setdiff(names(num_cols), "SalePrice"), asignar_grupo),
  r_pearson = sapply(setdiff(names(num_cols), "SalePrice"), function(col) {
    cor(num_cols[[col]], num_cols$SalePrice, method = "pearson", use = "pairwise.complete.obs")
  })
) %>%
  mutate(abs_r = abs(r_pearson)) %>%
  arrange(desc(abs_r))

cat("\n=== TOP 15 VARIABLES NUMÉRICAS POR CORRELACIÓN ABSOLUTA CON SalePrice ===\n")
print(head(cor_saleprice, 15))
write_csv(cor_saleprice, file.path(tab_dir, "eda_correlacion_saleprice.csv"))

top_cor <- head(cor_saleprice, 20)
p_cor_bar <- ggplot(top_cor, aes(x = reorder(variable, abs_r), y = r_pearson, fill = r_pearson > 0)) +
  geom_col(width = 0.72, show.legend = FALSE) +
  scale_fill_manual(values = c("TRUE" = "#2B8CBE", "FALSE" = "#E34A33")) +
  coord_flip() +
  labs(
    title = "Top 20 correlaciones lineales de Pearson con SalePrice",
    subtitle = "Variables numéricas en train.csv (pairwise complete observations)",
    x = NULL,
    y = "Correlación de Pearson (r)"
  ) +
  theme_minimal(base_size = 11)

ggsave(file.path(fig_dir, "03_top_correlaciones_saleprice.png"), p_cor_bar, width = 8.5, height = 6, dpi = 300)

vars_matriz <- c("SalePrice", head(cor_saleprice$variable, 14))
mat_cor <- cor(num_cols[, vars_matriz], method = "pearson", use = "pairwise.complete.obs")

png(file.path(fig_dir, "04_matriz_correlacion_top.png"), width = 2200, height = 2200, res = 300)
corrplot(
  mat_cor,
  method = "color",
  type = "upper",
  order = "hclust",
  addCoef.col = "black",
  number.cex = 0.65,
  tl.cex = 0.8,
  tl.col = "black",
  diag = FALSE,
  title = "Matriz de correlación (Pearson) — Variables numéricas principales",
  mar = c(0, 0, 2, 0)
)
dev.off()

full_cor <- cor(num_cols, method = "pearson", use = "pairwise.complete.obs")
diag(full_cor) <- NA
full_cor[lower.tri(full_cor)] <- NA

alta_colinealidad <- as.data.frame(as.table(full_cor)) %>%
  filter(!is.na(Freq)) %>%
  transmute(
    var1 = as.character(Var1),
    var2 = as.character(Var2),
    grupo_var1 = sapply(as.character(Var1), asignar_grupo),
    grupo_var2 = sapply(as.character(Var2), asignar_grupo),
    r_pearson = round(Freq, 4),
    abs_r = round(abs(Freq), 4)
  ) %>%
  filter(abs_r >= 0.70) %>%
  arrange(desc(abs_r))

cat("\n=== PARES DE VARIABLES NUMÉRICAS CON ALTA COLINEALIDAD (|r| >= 0.70) ===\n")
print(alta_colinealidad)
write_csv(alta_colinealidad, file.path(tab_dir, "eda_alta_colinealidad.csv"))

if ("Gr Liv Area" %in% names(train_df)) {
  q1_gla <- quantile(train_df$`Gr Liv Area`, 0.25, na.rm = TRUE)
  q3_gla <- quantile(train_df$`Gr Liv Area`, 0.75, na.rm = TRUE)
  iqr_gla <- IQR(train_df$`Gr Liv Area`, na.rm = TRUE)
  umbral_sup_gla <- q3_gla + 1.5 * iqr_gla

  df_gla <- train_df %>%
    mutate(
      posible_atipico = (`Gr Liv Area` > umbral_sup_gla) | (`Gr Liv Area` > 4000 & SalePrice < 300000)
    )

  p_gla <- ggplot(df_gla, aes(x = `Gr Liv Area`, y = SalePrice)) +
    geom_point(aes(color = posible_atipico), alpha = 0.65, size = 2) +
    geom_smooth(method = "lm", se = FALSE, color = "#1B9E77", linewidth = 0.9, linetype = "dashed") +
    geom_smooth(method = "loess", se = FALSE, color = "#D95F02", linewidth = 0.9) +
    scale_color_manual(
      values = c("FALSE" = "#2C5E8A", "TRUE" = "#D95F02"),
      labels = c("FALSE" = "Observación habitual", "TRUE" = "Posible atípico (revisión)")
    ) +
    scale_y_continuous(labels = scales::dollar_format(prefix = "$", big.mark = ",", accuracy = 1)) +
    labs(
      title = "Gr Liv Area vs. SalePrice en train.csv",
      subtitle = "Tendencia lineal OLS (verde punteada) vs. LOESS (naranja)",
      x = "Superficie habitable sobre rasante — Gr Liv Area (pies²)",
      y = "Precio de venta (USD)",
      color = NULL
    ) +
    theme_minimal(base_size = 11)

  ggsave(file.path(fig_dir, "05_gr_liv_area_vs_saleprice.png"), p_gla, width = 8.5, height = 5.5, dpi = 300)

  atipicos_gla <- df_gla %>%
    filter(posible_atipico) %>%
    select(any_of(c("Order", "PID", "Gr Liv Area", "SalePrice", "Neighborhood", "Overall Qual"))) %>%
    arrange(desc(`Gr Liv Area`))

  cat("\n=== POSIBLES ATÍPICOS DETECTADOS EN Gr Liv Area (REVISIÓN EXPLORATORIA) ===\n")
  print(atipicos_gla)
  write_csv(atipicos_gla, file.path(tab_dir, "eda_atipicos_gr_liv_area.csv"))
}

cat("\nEDA finalizado correctamente. Figuras y tablas guardadas.\n")