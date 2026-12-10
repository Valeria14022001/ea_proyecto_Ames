# Estadística Avanzada — Análisis y Predicción de Precios de Viviendas (Ames Housing)

Proyecto final de Estadística Avanzada.

## Descripción

Análisis estadístico y predicción de precios de venta de viviendas (`SalePrice`) mediante modelos de regresión lineal múltiple (OLS) y regularización Ridge (\(L_2\)) y Lasso (\(L_1\)) implementados en **R**. Se evalúan tanto la capacidad explicativa e inferencial como el desempeño predictivo fuera de muestra.

## Objetivos

- Realizar un análisis exploratorio de datos (EDA) sobre las características físicas, cualitativas y de ubicación de las viviendas.
- Construir un modelo de regresión lineal múltiple (OLS) e interpretar sus coeficientes, supuestos de Gauss-Markov, diagnóstico de residuos y multicolinealidad (VIF).
- Implementar modelos de regularización **Ridge** y **Lasso** con validación cruzada de 5 particiones (5-fold CV) para estudiar la estabilidad de los coeficientes y la selección de variables.
- Evaluar y comparar la capacidad de generalización sobre un conjunto de prueba independiente mediante **MAE**, **RMSE** y **R²**, en la escala monetaria original (USD).

## Datos del proyecto

Los tres archivos necesarios se incluyen en `data/raw/` y deben permanecer sin modificaciones:

- `train.csv`: 2,197 observaciones × 82 columnas (incluye `SalePrice`). Se utiliza para exploración, preprocesamiento, validación cruzada y entrenamiento.
- `test.csv`: 733 observaciones × 81 columnas (sin `SalePrice`).
- `target.csv`: 733 observaciones × 2 columnas (`Order`, `SalePrice`), emparejadas 1 a 1 con `test.csv` para la evaluación final fuera de muestra.

`AmesHousing.csv` es un respaldo opcional y no se requiere para ejecutar el proyecto. Los archivos `data/README.md` y `data/data_audit.md` contienen detalles técnicos y el registro de calidad de los datos.

## Stack de R

- **Lenguaje:** R 4.6.1 (versión utilizada para generar el entorno reproducible).
- **Manipulación y visualización:** `tidyverse` (`dplyr`, `readr`, `tidyr`, `ggplot2`).
- **Preprocesamiento y validación cruzada:** `rsample`, `recipes`.
- **Modelado lineal y diagnóstico:** `stats` (`lm`), `broom`, `car`.
- **Regularización:** `glmnet`.
- **Rutas y reproducibilidad:** `here`, `renv`.

Las versiones de los paquetes utilizados se registran en `renv.lock`.

## Instalación y ejecución reproducible

### Requisitos

- R 4.6.1, recomendado para reproducir el entorno registrado.
- RStudio.
- Git, para clonar el repositorio.

### 1. Obtener el proyecto

Clonar el repositorio:

```bash
git clone https://github.com/Valeria14022001/ea_proyecto_Ames.git
```

Abrir el archivo `ea_proyecto_Ames.Rproj` desde RStudio.

### 2. Restaurar las dependencias

El proyecto utiliza `renv` para administrar las dependencias y sus versiones.

Al abrir el proyecto, `.Rprofile` activa automáticamente `renv`. En la consola de RStudio ejecutar:

```r
renv::restore()
```

Este comando instala las versiones de los paquetes registradas en `renv.lock` dentro de la biblioteca local del proyecto.

Para comprobar que el entorno está correctamente configurado:

```r
renv::status()
```

El estado esperado es que no se detecten inconsistencias con el lockfile.

No es necesario instalar manualmente cada paquete mediante `install.packages()`: las dependencias están registradas en `renv.lock`.

### 3. Verificar los datos

Comprobar que existan los siguientes archivos:

```text
data/raw/train.csv
data/raw/test.csv
data/raw/target.csv
```

Los tres archivos están incluidos en el repositorio y no deben modificarse.

### 4. Ejecutar los análisis

Desde la raíz del proyecto, ejecutar los scripts en el siguiente orden:

```r
source("R/01_eda.R")
source("R/02_preprocessing.R")
source("R/03_ols.R")
source("R/04_regularization.R")
source("R/05_evaluation.R")
```

Cada script genera o actualiza sus respectivas salidas CSV, RDS y PNG dentro de `results/`.

Se recomienda respetar el orden indicado, ya que las etapas posteriores utilizan las definiciones y objetos generados en las anteriores.

#### Funcionamiento de cada script (`R/`)

| Script | Propósito y operaciones principales | Salidas generadas en `results/` |
|---|---|---|
| `R/utils.R` | Módulo auxiliar compartido: define constantes (`Order`, `PID`, `SalePrice`), listas de `NA` estructurales, lectura segura de CSV, cálculo de MAE/RMSE/R² en USD y utilidades de guardado. | Invocado por los demás scripts |
| `R/01_eda.R` | Audita dimensiones y duplicados de `train.csv` y `test.csv`, calcula estadísticos descriptivos de `SalePrice`, clasifica valores faltantes (estructurales vs. reales) y obtiene correlaciones de Pearson. | 3 tablas (`01_*.csv`/`.rds`) y 3 figuras (`01_*.png`) |
| `R/02_preprocessing.R` | Define `build_ames_recipe()` con `recipes` ajustada **solo en entrenamiento** (`Order`/`PID` como `id`, `NA` estructurales a `"None"`/`0`, imputación mediana/moda, `step_novel()`, `step_other(<1%)`, `step_dummy()`, `step_zv()` y `step_normalize()`), generando 215 predictores sin `NA`. | `02_preprocessing_audit.csv`/`.rds` |
| `R/03_ols.R` | Ajusta OLS (`lm()`), extrae coeficientes e IC al 95% (`broom`), identifica 7 términos linealmente dependientes (*aliased*), calcula VIF (`car::vif()`) sobre los 208 predictores de rango completo y genera diagnósticos de residuos y Distancia de Cook. | 5 tablas (`03_*.csv`/`.rds`) y 3 figuras (`03_*.png`) |
| `R/04_regularization.R` | Ajusta Ridge ($\alpha=0$) y Lasso ($\alpha=1$) con `glmnet::cv.glmnet()`, selecciona $\lambda_{\min}$ y $\lambda_{1se}$, compara coeficientes frente a OLS, grafica curva CV y trayectorias, y evalúa en CV externa anidada de 5 pliegues. | 4 tablas (`04_*.csv`/`.rds`) y 2 figuras (`04_*.png`) |
| `R/05_evaluation.R` | Compara OLS, Ridge y Lasso sobre los mismos 5 pliegues externos (con receta reajustada y $\lambda$ elegida por CV interna), entrena los modelos finales en `train.csv` y es el **único script que lee `target.csv`** para evaluar el conjunto de prueba ($n=733$) unido por `Order`. | 4 tablas (`05_*.csv`/`.rds`) y `05_test_predicted_vs_actual.png` |

### 5. Consultar los resultados

- `results/tables/`: tablas de auditoría, estadísticas descriptivas, diagnósticos, métricas y comparaciones de modelos.
- `results/figures/`: gráficas del análisis exploratorio, diagnóstico de OLS, regularización y evaluación de predicciones.

## Reproducibilidad

El proyecto utiliza una semilla de 2026 para los procedimientos aleatorios.

La reproducibilidad del entorno se administra mediante `renv`:

- `.Rprofile` activa `renv` al abrir el proyecto.
- `renv.lock` registra las versiones de R y de los paquetes utilizados.
- `renv/activate.R` contiene el mecanismo de activación de `renv`.
- `renv/settings.json` conserva la configuración del proyecto.

La biblioteca local de paquetes no se incluye en GitHub. Se reconstruye mediante `renv::restore()` a partir del lockfile.

Si se modifican las dependencias del proyecto, se debe actualizar `renv.lock` mediante `renv::snapshot()` y versionar los cambios correspondientes.

