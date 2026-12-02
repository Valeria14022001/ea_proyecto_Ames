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
Los archivos fuente se encuentran localmente en `data/raw/`:
- `train.csv`: 2,197 observaciones × 82 columnas (incluye `SalePrice`). Se utiliza exclusivamente para exploración, preprocesamiento, validación cruzada ($k = 5$) y entrenamiento.
- `test.csv`: 733 observaciones × 81 columnas (sin `SalePrice`).
- `target.csv`: 733 observaciones × 2 columnas (`Order`, `SalePrice`), emparejadas 1 a 1 con `test.csv` para la evaluación final fuera de muestra.
- `AmesHousing.csv`: 2,930 observaciones × 82 columnas (conjunto completo, no se utilizará).

Los archivos `data/README.md` y `data/data_audit.md` tienen detalles técnicos y registro de calidad.

## Stack de R
- **Lenguaje:** R ($\ge 4.3$)
- **Manipulación y visualización:** `tidyverse` (`dplyr`, `readr`, `tidyr`, `ggplot2`)
- **Preprocesamiento y validación cruzada:** `rsample`, `recipes`
- **Modelado lineal y diagnóstico:** `stats` (`lm`), `broom`, `car`
- **Regularización:** `glmnet`
- **Reproducibilidad y reportes:** `renv`, `here`, `quarto`, `knitr`

## Instalación y ejecución reproducible
1. Clonar el repositorio y abrir `ea_proyecto_Ames.Rproj` en RStudio (o situarse en la raíz del proyecto).
2. Restaurar el entorno exacto de paquetes en R:
   ```r
   install.packages("renv")
   renv::restore()