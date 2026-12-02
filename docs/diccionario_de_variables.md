# Diccionario de Variables — Ames Housing Dataset

Este diccionario describe la estructura real de los archivos locales (`train.csv`, `test.csv`, `target.csv`, `AmesHousing.csv`), respetando los **nombres exactos de columna con espacios** presentes en los archivos CSV.

## 1. Identificadores y Variable Objetivo

| Nombre exacto en CSV | Tipo en R | Escala / Unidades | Descripción | Rol en el modelo |
| :--- | :--- | :--- | :--- | :--- |
| **`Order`** | `numeric` (entero) | Secuencial ($1\dots 2930$) | Número de observación y clave exacta de unión entre `test.csv` y `target.csv`. | **Identificador (`id`)** — Excluido de $X$. |
| **`PID`** | `numeric` (entero) | Código catastral | Identificador de parcela (*Parcel ID*) de la ciudad de Ames. | **Identificador (`id`)** — Excluido de $X$. |
| **`SalePrice`** | `numeric` (continua) | Dólares (USD) | Precio final de venta de la propiedad. | **Variable objetivo ($Y$)** — Escala original USD. |

## 2. Clasificación Funcional de las 79 Variables Explicativas ($X$)

### A. Superficie y Dimensiones (Numéricas Continuas)
Variables de área física del terreno, la vivienda y sus anexos (propensas a multicolinealidad):
- **`Gr Liv Area`:** Área habitable sobre el nivel del suelo (pies cuadrados). Predictor clave.
- **`Total Bsmt SF`:** Superficie total del sótano (pies cuadrados).
- **`1st Flr SF` / `2nd Flr SF`:** Superficie del primer y segundo piso (pies cuadrados).
- **`Low Qual Fin SF`:** Superficie terminada de baja calidad en todos los pisos (pies cuadrados).
- **`BsmtFin SF 1` / `BsmtFin SF 2` / `Bsmt Unf SF`:** Áreas terminadas (tipos 1 y 2) y sin terminar del sótano (pies cuadrados).
- **`Lot Area`:** Superficie total del lote (pies cuadrados).
- **`Lot Frontage`:** Pies lineales de calle conectados a la propiedad (contiene `NA` reales).
- **`Garage Area`:** Superficie del garaje (pies cuadrados).
- **`Mas Vnr Area`:** Superficie de revestimiento de mampostería (pies cuadrados).
- **`Wood Deck SF`**, **`Open Porch SF`**, **`Enclosed Porch`**, **`3Ssn Porch`**, **`Screen Porch`**, **`Pool Area`**, **`Misc Val`:** Áreas exteriores, piscina y valor de amenidades adicionales.

### B. Calidad y Condición Física (Numéricas Ordinales y Categóricas Ordinales)
- **Escala numérica 1–10:**
  - **`Overall Qual`:** Calidad general de materiales y acabados (1 = Muy pobre a 10 = Muy excelente).
  - **`Overall Cond`:** Condición general de conservación (1 = Muy pobre a 10 = Muy excelente).
- **Escalas cualitativas (`Ex`, `Gd`, `TA`, `Fa`, `Po` y `NA` = sin característica):**
  - **`Exter Qual` / `Exter Cond`:** Calidad y condición del material exterior.
  - **`Bsmt Qual` / `Bsmt Cond` / `Bsmt Exposure`:** Altura, condición y exposición del sótano.
  - **`BsmtFin Type 1` / `BsmtFin Type 2`:** Calidad del área terminada del sótano (`GLQ`, `ALQ`, `BLQ`, `Rec`, `LwQ`, `Unf`, `NA`).
  - **`Heating QC`:** Calidad y condición de la calefacción.
  - **`Kitchen Qual`:** Calidad de la cocina.
  - **`Fireplace Qu`:** Calidad de la chimenea (`NA` = 0 chimeneas).
  - **`Garage Finish` / `Garage Qual` / `Garage Cond`:** Acabado interior, calidad y condición del garaje (`NA` = sin garaje).
  - **`Pool QC`:** Calidad de la piscina (`NA` = sin piscina).
  - **`Fence`:** Calidad de la cerca (`GdPrv`, `MnPrv`, `GdWo`, `MnWw`, `NA` = sin cerca).
  - **`Functional`:** Funcionalidad general de la vivienda (`Typ`, `Min1`, `Min2`, `Mod`, `Maj1`, `Maj2`, `Sev`, `Sal`).
  - **`Paved Drive`:** Entrada pavimentada (`Y`, `P`, `N`).

### C. Capacidad, Conteos y Antigüedad (Numéricas Discretas)
- **`Year Built`:** Año original de construcción.
- **`Year Remod/Add`:** Año de remodelación o ampliación (igual a `Year Built` si no hubo cambios).
- **`Garage Yr Blt`:** Año de construcción del garaje (`NA` cuando no existe garaje).
- **`Bedroom AbvGr` / `Kitchen AbvGr`:** Dormitorios y cocinas sobre el nivel del suelo.
- **`Full Bath` / `Half Bath`:** Baños completos y medios baños sobre el nivel del suelo.
- **`Bsmt Full Bath` / `Bsmt Half Bath`:** Baños completos y medios baños en el sótano.
- **`TotRms AbvGrd`:** Total de habitaciones sobre el nivel del suelo (excluye baños).
- **`Fireplaces`:** Número de chimeneas.
- **`Garage Cars`:** Capacidad del garaje en número de automóviles.
- **`Mo Sold` / `Yr Sold`:** Mes y año de la transacción de venta.

### D. Ubicación, Tipología y Construcción (Categóricas Nominales)
Se codifican mediante variables indicadoras (*dummies*) dentro de `recipes`:
- **`Neighborhood`:** Ubicación física dentro de Ames (28 vecindarios en el conjunto completo).
- **`MS SubClass`:** Tipo de vivienda involucrada en la venta (código numérico tratado como factor nominal).
- **`MS Zoning`:** Clasificación de zonificación (`RL`, `RM`, `FV`, `RH`, `C (all)`, etc.).
- **`Street` / `Alley`:** Tipo de acceso vial y callejón (`NA` = sin acceso por callejón).
- **`Lot Shape` / `Land Contour` / `Lot Config` / `Land Slope`:** Geometría, topografía, configuración y pendiente del terreno.
- **`Utilities`:** Servicios públicos disponibles.
- **`Condition 1` / `Condition 2`:** Proximidad a arterias viales, ferrocarril o parques.
- **`Bldg Type` / `House Style`:** Tipo de edificación (`1Fam`, `2fmCon`, `Duplex`, `TwnhsE`, `Twnhs`) y estilo (`1Story`, `2Story`, `1.5Fin`, etc.).
- **`Roof Style` / `Roof Matl`:** Tipo y material del techo.
- **`Exterior 1st` / `Exterior 2nd`:** Revestimiento exterior primario y secundario.
- **`Mas Vnr Type`:** Tipo de revestimiento de mampostería.
- **`Foundation`:** Tipo de cimentación (`PConc`, `CBlock`, `BrkTil`, etc.).
- **`Heating` / `Central Air` / `Electrical`:** Tipo de calefacción, aire acondicionado central (`Y`/`N`) y sistema eléctrico.
- **`Garage Type`:** Ubicación del garaje (`Attchd`, `Detchd`, `BuiltIn`, `NA` = sin garaje, etc.).
- **`Misc Feature`:** Característica miscelánea (`Elev`, `Gar2`, `Othr`, `Shed`, `TenC`, `NA` = ninguna).
- **`Sale Type` / `Sale Condition`:** Tipo y condición de venta (`WD`, `New`, `Normal`, `Partial`, `Abnorml`, etc.).