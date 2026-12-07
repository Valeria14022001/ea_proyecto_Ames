# Estadística Avanzada — Análisis y Predicción de Precios de Viviendas (Ames Housing)

Proyecto final

## Descripción
Análisis estadístico y predicción de precios de venta de viviendas (`SalePrice`) mediante modelos de regresión lineal múltiple (OLS) y regularización Ridge ($L_2$) y Lasso ($L_1$) implementados en **R**, evaluando tanto la capacidad explicativa e inferencial como el desempeño predictivo fuera de muestra.

## Objetivos
- Realizar un análisis exploratorio de datos (EDA) sobre las características físicas, cualitativas y de ubicación de las viviendas.
- Construir un modelo de regresión lineal múltiple (OLS) e interpretar sus coeficientes, supuestos de Gauss-Markov, diagnóstico de residuos y multicolinealidad ($\text{VIF}$).
- Implementar modelos de regularización **Ridge** y **Lasso** con validación cruzada de 5 particiones ($5\text{-fold CV}$) para estudiar la estabilidad de los coeficientes y la selección de variables.
- Evaluar y comparar la capacidad de generalización sobre un conjunto de prueba independiente mediante **MAE**, **RMSE** y **$R^2$** en la escala monetaria original (USD).

## Datos del proyecto
Los tres archivos necesarios se incluyen en `data/raw/` y deben permanecer sin
modificación:
- `train.csv`: 2,197 observaciones × 82 columnas (incluye `SalePrice`). Se utiliza exclusivamente para exploración, preprocesamiento, validación cruzada ($k = 5$) y entrenamiento.
- `test.csv`: 733 observaciones × 81 columnas (sin `SalePrice`).
- `target.csv`: 733 observaciones × 2 columnas (`Order`, `SalePrice`), emparejadas 1 a 1 con `test.csv` para la evaluación final fuera de muestra.

`AmesHousing.csv` es un respaldo opcional y no se requiere para ejecutar el
proyecto. Los archivos `data/README.md` y `data/data_audit.md` tienen detalles
técnicos y registro de calidad.

## Stack de R
- **Lenguaje:** R ($\ge 4.3$)
- **Manipulación y visualización:** `tidyverse` (`dplyr`, `readr`, `tidyr`, `ggplot2`)
- **Preprocesamiento y validación cruzada:** `rsample`, `recipes`
- **Modelado lineal y diagnóstico:** `stats` (`lm`), `broom`, `car`
- **Regularización:** `glmnet`
- **Reproducibilidad y reportes:** `here`, `quarto`, `knitr`

## Instalación y ejecución reproducible
1. Clonar el repositorio y abrir `ea_proyecto_Ames.Rproj` en RStudio (o situarse en la raíz del proyecto).
2. Verificar que existan `data/raw/train.csv`, `data/raw/test.csv` y
   `data/raw/target.csv`. Se incluyen en el repositorio; no deben editarse.
3. Instalar las dependencias en una sesión nueva de R:
   ```r
   install.packages(c(
     "tidyverse", "here", "rsample", "recipes", "broom", "car",
     "glmnet", "quarto", "knitr"
   ))
   ```
4. Desde la raíz del proyecto, ejecutar los scripts en este orden:
   ```r
   source("R/01_eda.R")
   source("R/02_preprocessing.R")
   source("R/03_ols.R")
   source("R/04_regularization.R")
   source("R/05_evaluation.R")
   ```
   Cada script sobrescribe sus propias salidas CSV y PNG dentro de `results/`.
5. Para compilar los documentos una vez generados los resultados:
   ```r
   quarto::quarto_render("reports/informe_final.qmd")
   quarto::quarto_render("presentation/defensa_ames.qmd")
   ```

## Reproducibilidad

La semilla del proyecto es 2026. Las versiones exactas de paquetes pueden variar
entre instalaciones; antes de una entrega que requiera congelarlas, ejecutar
`renv::init()` y `renv::snapshot()` y versionar el `renv.lock` generado. No se
incluye un lockfile vacío porque no permite restaurar dependencias.

## Resultado principal

Los resultados publicados corresponden a una ejecución previa sobre los datos
incluidos. Lasso con `lambda.min` obtuvo el menor RMSE de prueba, pero Ridge con
`lambda.min` quedó muy cerca; la comparación de modelos debe interpretarse como
una diferencia práctica pequeña, no como una superioridad concluyente.
