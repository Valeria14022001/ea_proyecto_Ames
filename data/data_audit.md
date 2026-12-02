# Auditoría de Calidad y Estructura de Datos (`data_audit.md`)

Registro técnico de la **Etapa 1 (Comprensión y Exploración de Datos)** sobre los archivos locales del proyecto Ames Housing.

## 1. Verificación estructural de archivos locales

| Archivo | Filas | Columnas | ¿Incluye `SalePrice`? | Nulos en `SalePrice` | Total de celdas `NA` | Rol asignado |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| `train.csv` | 2,197 | 82 | Sí | 0 | 11,868 | Entrenamiento y $5\text{-fold CV}$ |
| `test.csv` | 733 | 81 | No | — | 3,881 | Predicción fuera de muestra |
| `target.csv` | 733 | 2 | Sí | 0 | 0 | Evaluación final (unido por `Order`) |
| `AmesHousing.csv` | 2,930 | 82 | Sí | 0 | 15,749 | Respaldo íntegro (no modelar) |

### Hallazgos clave de integridad
- **Consistencia de partición:** $2,197 + 733 = 2,930$ registros exactos. No existe traslape de valores de `Order` entre `train.csv` y `test.csv`.
- **Emparejamiento `test.csv` – `target.csv`:** La secuencia de `Order` en `test.csv` coincide 1 a 1 con `target.csv`.

## 2. Resumen de variables e identificadores
- **Identificadores (`2`):** `Order` (entero secuencial) y `PID` (identificador catastral). Se asignan al rol `"id"` en `recipes` y se excluyen de la matriz de diseño $X$.
- **Variable objetivo (`1`):** `SalePrice` (numérica continua en USD, sin valores faltantes).
- **Variables explicativas (`79`):** Clasificadas por tipo y dominio en `docs/diccionario_de_variables.md`.
- **Registros duplicados en `train.csv`:** `[COMPLETAR TRAS EJECUTAR R/01_eda.R]`.

## 3. Estadísticos descriptivos de `SalePrice` (sobre `train.csv`, $n = 2,197$)

| Estadístico | Valor observado en `train.csv` | Implicación metodológica |
| :--- | :---: | :--- |
| **Conteo válido ($n$)** | `2,197` | Sin valores faltantes en la variable respuesta. |
| **Media (USD)** | `[PENDIENTE: R/01_eda.R]` | Línea base para contextualizar MAE y RMSE. |
| **Desviación estándar (USD)** | `[PENDIENTE: R/01_eda.R]` | Referencia de dispersión total de precios. |
| **Mediana (USD)** | `[PENDIENTE: R/01_eda.R]` | Comparar con media para evaluar sesgo positivo. |
| **Mínimo / Máximo (USD)** | `[PENDIENTE: R/01_eda.R]` | Identificar viviendas extremas. |
| **Asimetría (*Skewness*)** | `[PENDIENTE: R/01_eda.R]` | Documentar comportamiento en cola derecha; el modelado principal mantiene escala USD original. |

## 4. Auditoría de valores faltantes (`NA`) y estrategia de imputación
En Ames Housing, la mayoría de los `NA` representan **ausencia estructural de la característica** (por ejemplo, vivienda sin piscina, sin sótano o sin garaje) y no datos perdidos aleatoriamente:

| Familia / Variables | Naturaleza del `NA` | Tratamiento acordado dentro de `recipes` (ajustado solo en `train.csv`) |
| :--- | :--- | :--- |
| `Pool QC`, `Misc Feature`, `Alley`, `Fence`, `Fireplace Qu` | Estructural (instalación inexistente) | Imputar nivel categórico `"None"`. |
| `Garage Type`, `Garage Finish`, `Garage Qual`, `Garage Cond` | Estructural (vivienda sin garaje) | Imputar nivel categórico `"None"`. |
| `Garage Yr Blt`, `Garage Cars`, `Garage Area` | Estructural cuando no hay garaje | Imputar `0` cuando corresponde a ausencia de garaje (o mediana en casos aislados). |
| `Bsmt Qual`, `Bsmt Cond`, `Bsmt Exposure`, `BsmtFin Type 1`, `BsmtFin Type 2` | Estructural (vivienda sin sótano) | Imputar nivel categórico `"None"`. |
| `BsmtFin SF 1`, `BsmtFin SF 2`, `Bsmt Unf SF`, `Total Bsmt SF`, `Bsmt Full Bath`, `Bsmt Half Bath` | Estructural (sin sótano) | Imputar `0`. |
| `Mas Vnr Type` / `Mas Vnr Area` | Estructural / residual | Imputar `"None"` en tipo y `0` (o mediana) en área. |
| `Lot Frontage`, `Electrical`, y otros faltantes puntuales | Dato faltante real | Imputar mediana (numéricas) y moda (categóricas) calculadas **únicamente en `train.csv`**. |

## 5. Multicolinealidad esperada y observaciones atípicas
- **Pares de alta colinealidad esperada:** `Garage Cars` vs. `Garage Area`, `Gr Liv Area` vs. `TotRms AbvGrd`, `Total Bsmt SF` vs. `1st Flr SF`, y `Year Built` vs. `Garage Yr Blt`.
- **Observaciones atípicas:** Revisar en `R/01_eda.R` viviendas con `Gr Liv Area > 4,000` sq ft y precio bajo en `train.csv` (ventas parciales documentadas en la literatura de Ames Housing). Por criterio de integridad muestral, se conservarán todas las observaciones de `train.csv` en los modelos principales y se documentará su influencia en el diagnóstico de residuos de OLS.