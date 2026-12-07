# Metodología Estadística y Computacional en R

Se articulan siete etapas secuenciales implementadas en **R**, garantizando reproducibilidad absoluta, ausencia de fuga de información (*data leakage*) y distinción rigurosa entre inferencia estadística y predicción. 
**Se pretende primero desarrollar cada quién su parte en los archivos .R por separado, y posteriormente unificar todo en uno de los notebooks, ya sea el .Rmd o el .ipynb**

## Etapa 1. Comprensión y Exploración de Datos (`R/01_eda.R`)
- **Inspección estructural:** Verificación de dimensiones de `train.csv` ($2,197 \times 82$), `test.csv` ($733 \times 81$) y `target.csv` ($733 \times 2$).
- **Análisis univariado:** Estadísticos de tendencia central, dispersión y asimetría de `SalePrice` en USD; evaluación de frecuencias y patrones de `NA` en las 79 variables explicativas.
- **Análisis bivariado:** Correlaciones lineales de Pearson entre variables numéricas y con `SalePrice`, identificando grupos con alta multicolinealidad y posibles valores atípicos en superficie habitable (`Gr Liv Area`).

## Etapa 2. Limpieza y Preprocesamiento Reproducible (`R/02_preprocessing.R`)
- **Aislamiento estricto del conjunto de prueba:** Todo parámetro de preprocesamiento (medianas, modas, niveles frecuentes, medias y desviaciones estándar) se estima **únicamente** con `train.csv` (y dentro de cada pliegue de entrenamiento durante la validación cruzada).
- **Semilla fija:** `set.seed(2026)` para particiones y validación cruzada.
- **Secuencia en `recipes`:**
  1. Asignar rol `"id"` a `Order` y `PID` (`recipes::update_role()`).
  2. Convertir variables categóricas (incluyendo `MS SubClass`) a `factor`.
  3. Imputar `NA` estructurales con nivel `"None"` en variables categóricas de instalaciones opcionales (`Alley`, `Bsmt*`, `Fireplace Qu`, `Garage*`, `Pool QC`, `Fence`, `Misc Feature`, `Mas Vnr Type`) y con `0` en superficies/conteos asociados (`Bsmt*`, `Garage*`, `Mas Vnr Area`).
  4. Imputar faltantes reales restantes mediante `step_impute_median()` (numéricas) y `step_impute_mode()` (nominales).
  5. Agrupar categorías con frecuencia menor al 1% (`step_other(..., threshold = 0.01)`) y habilitar manejo seguro de niveles nuevos (`step_novel()`, `step_unknown()`).
  6. Generar codificación *dummy* con categoría de referencia (`step_dummy(..., one_hot = FALSE)`), eliminar columnas de varianza cero (`step_zv()`) y estandarizar predictores (`step_normalize()`).

## Etapa 3. Regresión Lineal Múltiple — OLS (`R/03_ols.R`)
- **Especificación:**
  $$Y_i = \beta_0 + \sum_{j=1}^{p} \beta_j X_{ij} + \varepsilon_i$$
- **Estimación e inferencia:** Ajuste con `stats::lm()` sobre `train.csv` preprocesado; extracción de estimadores $\hat{\beta}_j$, errores estándar, estadísticos $t$, $p$-valores, intervalos de confianza al 95% (`broom::tidy(..., conf.int = TRUE)`), $R^2$ y $R^2$ ajustado.
- **Diagnóstico de supuestos y multicolinealidad:**
  - Gráficas de residuos vs. valores ajustados (linealidad y homocedasticidad), Q-Q normal de residuos estandarizados (normalidad) y distancia de Cook / apalancamiento (observaciones influyentes).
  - Evaluación de multicolinealidad mediante Factor de Inflación de la Varianza ($\text{VIF}$ con `car::vif()`) y revisión de posibles dependencias lineales (`alias()`).
- **Disciplina inferencial:** Los coeficientes se interpretan como asociaciones condicionales dentro de la muestra; se documenta explícitamente el incumplimiento de homocedasticidad/normalidad en colas si ocurre.

## Etapa 4. Regularización Ridge y Lasso (`R/04_regularization.R`)
- **Particiones de validación cruzada:** Se usa una validación cruzada externa de 5 pliegues estratificada por `SalePrice` para comparar los modelos. En cada pliegue exterior, Ridge y Lasso seleccionan $\lambda$ mediante una validación interna aplicada solo al subconjunto de análisis.
- **Modelos penalizados (`glmnet`):**
  - **Ridge ($\alpha = 0$):** Minimiza $\sum_{i=1}^n (y_i - \hat{y}_i)^2 + \lambda \sum_{j=1}^p \beta_j^2$, contrayendo coeficientes de variables colineales sin anularlos.
  - **Lasso ($\alpha = 1$):** Minimiza $\sum_{i=1}^n (y_i - \hat{y}_i)^2 + \lambda \sum_{j=1}^p |\beta_j|$, realizando contracción y selección automática de variables ($\hat{\beta}_j = 0$).
- **Selección de $\lambda$:** Mediante `glmnet::cv.glmnet()` dentro del subconjunto de análisis de cada pliegue exterior, registrando tanto $\lambda_{\min}$ (mínimo error CV) como $\lambda_{1\text{se}}$ (regla de un error estándar para mayor parsimonia). Para el único modelo final que se evalúa en prueba, se vuelve a seleccionar $\lambda$ usando todo `train.csv`.
- **Nota estadística:** No se reportan $p$-valores clásicos para los coeficientes de Ridge y Lasso, dado que la penalización introduce sesgo deliberado y la selección post-regularización invalida la inferencia estándar.

## Etapa 5. Validación y Comparación (`R/05_evaluation.R`)
- **Métricas homogéneas en escala original (USD):**
  - $\text{MAE} = \frac{1}{m}\sum_{i=1}^m |y_i - \hat{y}_i|$
  - $\text{RMSE} = \sqrt{\frac{1}{m}\sum_{i=1}^m (y_i - \hat{y}_i)^2}$
  - $R^2 = 1 - \frac{\sum_{i=1}^m (y_i - \hat{y}_i)^2}{\sum_{i=1}^m (y_i - \bar{y})^2}$
- **Protocolo de evaluación:**
  1. Comparar media y desviación estándar de MAE, RMSE y $R^2$ a través de los mismos 5 pliegues de `train.csv`.
  2. Aplicar la receta ajustada en `train.csv` (`recipes::bake()`) sobre `test.csv`, predecir con OLS, Ridge y Lasso, unir por `Order` con `target.csv` ($n = 733$) y reportar las métricas definitivas fuera de muestra.

## Etapa 6. Interpretación y Complementos Opcionales
- Síntesis del compromiso sesgo-varianza, estabilidad de coeficientes ante multicolinealidad y balance entre interpretabilidad (OLS) y parsimonia/precisión (Ridge/Lasso).
- **Complementos estrictamente opcionales:** Únicamente si las Etapas 1–5 concluyen antes del sábado 5 de diciembre, se evaluará la sensibilidad de la respuesta bajo $\log(1 + \text{SalePrice})$ o la varianza explicada mediante PCA sobre predictores numéricos estandarizados, sin alterar los resultados principales.

## Etapa 7. Conclusiones y Defensa
- Respuesta estructurada a las cinco preguntas de investigación, redacción del informe reproducible (`reports/informe_final.qmd`) y preparación de la defensa oral.
