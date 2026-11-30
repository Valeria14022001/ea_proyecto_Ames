# Diccionario de Variables — Ames Housing Dataset

Este documento describe la estructura conceptual y el tratamiento metodológico previsto para las variables del conjunto de datos **Ames Iowa Housing Data for Regression Models** (`marcopale/housing`).

> **ℹ️ Nota metodológica importante:** Dado que este repositorio en Kaggle es un derivado del dataset clásico *Ames Housing*, el listado exacto de columnas y si ya vienen pre-limpiadas o en formato crudo debe verificarse durante la **Etapa 1 (EDA)**. A continuación se detallan la variable objetivo y las familias de variables estándar del dataset Ames Housing.

---

## 1. Variable Objetivo

| Variable | Tipo | Escala / Unidades | Descripción | Tratamiento en el Proyecto |
| :--- | :--- | :--- | :--- | :--- |
| **`SalePrice`** | Numérica continua | Dólares (USD) | Precio de venta final de la propiedad. | Variable dependiente ($Y$). Se usará en escala original como referencia principal. Se evaluará $\log(1 + \text{SalePrice})$ solo como análisis de sensibilidad si presenta fuerte asimetría positiva. |

---

## 2. Clasificación Funcional de Variables Explicativas ($X$)

Las ~80 variables explicativas estándar del dataset Ames Housing se agrupan en cuatro categorías funcionales y estadísticas:

### A. Variables de Superficie y Dimensiones (Numéricas Continuas)
Miden el tamaño físico de la vivienda, el terreno y sus áreas específicas. Suelen presentar **alta correlación entre sí (multicolinealidad)** y fuerte asociación lineal con `SalePrice`.
* **`GrLivArea`:** Área habitable sobre el nivel del suelo (pies cuadrados). *(Predictor clave).*
* **`TotalBsmtSF`:** Superficie total del sótano (pies cuadrados).
* **`1stFlrSF` / `2ndFlrSF`:** Superficie del primer y segundo piso (pies cuadrados). *(Nota: La suma suele ser altamente colineal con `GrLivArea`).*
* **`LotArea`:** Tamaño total del lote/terreno (pies cuadrados).
* **`LotFrontage`:** Pies lineales de calle conectados a la propiedad. *(Suele presentar valores faltantes).*
* **`GarageArea`:** Tamaño del garaje (pies cuadrados).
* **`MasVnrArea`:** Área de revestimiento de mampostería (pies cuadrados).
* **`WoodDeckSF`, `OpenPorchSF`, `EnclosedPorch`, `PoolArea`:** Áreas exteriores y amenidades.

### B. Variables de Calidad y Condición (Ordinales)
Evalúan el estado físico y los acabados de la propiedad. En el dataset original suelen venir codificadas en escalas del 1 al 10 o mediante etiquetas de texto (`Ex` = Excelente, `Gd` = Bueno, `TA` = Promedio/Típico, `Fa` = Regular, `Po` = Pobre, `NA` = No aplica/Sin característica).
* **`OverallQual`:** Calidad general del material y acabado de la vivienda (escala 1 a 10). *(Uno de los predictores más fuertes de `SalePrice`).*
* **`OverallCond`:** Calificación de la condición general de la vivienda (escala 1 a 10).
* **`ExterQual` / `ExterCond`:** Calidad y condición del material exterior.
* **`BsmtQual` / `BsmtCond` / `BsmtExposure`:** Altura, condición y exposición del sótano.
* **`KitchenQual`:** Calidad de la cocina.
* **`GarageQual` / `GarageCond`:** Calidad y condición del garaje.
* **`FireplaceQu`:** Calidad de la chimenea.

### C. Variables de Capacidad y Antigüedad (Numéricas Discretas)
Conteos de espacios y fechas de construcción o remodelación.
* **`YearBuilt`:** Año original de construcción.
* **`YearRemodAdd`:** Año de remodelación (igual a `YearBuilt` si no hubo remodelación).
* **`GarageYrBlt`:** Año de construcción del garaje. *(Suele tener faltantes cuando la casa no tiene garaje).*
* **`BedroomAbvGr`:** Número de dormitorios sobre el nivel del suelo.
* **`FullBath` / `HalfBath` / `BsmtFullBath` / `BsmtHalfBath`:** Conteo de baños completos y medios baños.
* **`TotRmsAbvGrd`:** Total de habitaciones sobre el nivel del suelo (sin incluir baños). *(Alta colinealidad con `GrLivArea`).*
* **`GarageCars`:** Capacidad del garaje en número de autos. *(Alta colinealidad con `GarageArea`).*
* **`Fireplaces`:** Número de chimeneas.
* **`MoSold` / `YrSold`:** Mes y año en que se realizó la venta.

### D. Variables de Ubicación, Estilo y Construcción (Categóricas Nominales)
Describen características cualitativas sin orden intrínseco. Requieren codificación mediante **One-Hot Encoding** dentro del *pipeline*.
* **`Neighborhood`:** Ubicación física dentro de los límites de la ciudad de Ames (25 vecindarios aproximadamente). *(Alta relevancia explicativa y predictiva).*
* **`MSZoning`:** Clasificación general de zonificación de la venta (ej. Residencial baja densidad, comercial, etc.).
* **`BldgType` / `HouseStyle`:** Tipo de vivienda (unifamiliar, dúplex, townhouse) y estilo (1 piso, 2 pisos, etc.).
* **`RoofStyle` / `RoofMatl`:** Tipo y material del techo.
* **`Exterior1st` / `Exterior2nd`:** Revestimiento exterior de la casa.
* **`Foundation`:** Tipo de cimentación.
* **`Heating` / `CentralAir` / `Electrical`:** Sistemas de calefacción, aire acondicionado central y sistema eléctrico.
* **`GarageType`:** Ubicación del garaje (integrado, separado, etc.).
* **`SaleType` / `SaleCondition`:** Tipo y condición de la transacción de venta.

---

## 3. Regla de Interpretación de Valores Faltantes (`NA`)

> **⚠️ Decisiones Técnicas Pendientes (Validar al inspeccionar el archivo descargado):**
> En el dataset original de Ames Housing, muchos valores `NA` **no son datos perdidos**, sino que indican la **ausencia física de una característica** (por ejemplo, `PoolQC = NA` significa "sin piscina", `GarageType = NA` significa "sin garaje", `BsmtQual = NA` significa "sin sótano").
> 1. Verificar si la versión de `marcopale/housing` conserva las etiquetas `NA` originales o si ya fueron transformadas.
> 2. Acordar con el compañero de equipo la imputación diferenciada: imputar con `"None"` o `0` los `NA` estructurales (ausencia de instalación) e imputar con mediana/moda los verdaderos datos faltantes (como `LotFrontage` o `Electrical`).