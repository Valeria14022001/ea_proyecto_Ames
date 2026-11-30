# Auditoría de Calidad y Estructura de Datos (`data_audit.md`)

Este documento sirve como registro técnico oficial de la **Etapa 1 (Comprensión y Exploración de Datos)** sobre el dataset descargado mediante `kagglehub.dataset_download("marcopale/housing")`.

> **ℹ️ Estado del documento:** **Plantilla de Auditoría Lista para Ejecución (Día 1 y Día 2)**. Los campos marcados con `[PENDIENTE DE EJECUCIÓN]` deberán rellenarse con los valores exactos obtenidos tras ejecutar el script de inspección en Python, sin realizar suposiciones previas.

---

## 1. Inventario de Archivos Descargados

Al ejecutar el código de descarga de `kagglehub`, registrar los archivos contenidos en la ruta local:

| Nombre del Archivo | Tamaño (KB/MB) | Número de Filas | Número de Columnas | Rol Asignado en el Proyecto |
| :--- | :--- | :--- | :--- | :--- |
| `[ej. train.csv / housing.csv]` | `[PENDIENTE]` | `[Esperado: 1,460]` | `[Esperado: ~81]` | Conjunto base para partición 80/20 |
| `[Otro archivo si existe, ej. test.csv]` | `[PENDIENTE]` | `[PENDIENTE]` | `[PENDIENTE]` | `[Verificar si tiene SalePrice]` |

* **Observación crítica sobre conjuntos de prueba externos:** En plataformas como Kaggle, el archivo `test.csv` suele **no incluir** la columna `SalePrice`. Por ello, conforme a la metodología del proyecto, el modelado y la evaluación se realizarán particionando el conjunto completo que sí contiene `SalePrice` (1,460 observaciones) en **80% entrenamiento** ($\approx 1,168$) y **20% prueba independiente** ($\approx 292$).

---

## 2. Resumen Estructural y Tipos de Datos

* **Identificador único (`Id`):** Verificar si existe una columna `Id` secuencial. *(Nota: Debe eliminarse antes de entrenar los modelos para evitar ruido o fuga de información).*
* **Conteo por tipo de dato (antes de preprocesamiento):**
  * Variables numéricas (`int64`, `float64`): `[PENDIENTE DE EJECUCIÓN]`
  * Variables categóricas / texto (`object`, `category`): `[PENDIENTE DE EJECUCIÓN]`
  * Registros duplicados exactos: `[PENDIENTE DE EJECUCIÓN — Esperado: 0]`

---

## 3. Auditoría de la Variable Objetivo (`SalePrice`)

Completar tras generar el histograma y boxplot de `SalePrice` sobre el conjunto completo (o exploratorio inicial):

| Estadístico | Valor Observado | Implicación Metodológica |
| :--- | :--- | :--- |
| **Conteo válido ($n$)** | `[PENDIENTE — Esperado: 1,460]` | Verificar que no existan nulos en `SalePrice`. |
| **Media (USD)** | `[PENDIENTE]` | Referencia para interpretar la magnitud del MAE y RMSE. |
| **Desviación Estándar (USD)** | `[PENDIENTE]` | Medida base de dispersión total. |
| **Mediana (USD)** | `[PENDIENTE]` | Comparar con la media para evaluar asimetría. |
| **Mínimo / Máximo (USD)** | `[PENDIENTE]` | Detectar propiedades extremadamente económicas o de lujo. |
| **Coeficiente de Asimetría (*Skewness*)** | `[PENDIENTE]` | Si es $> 1.0$, justifica realizar el experimento de sensibilidad con $\log(1 + \text{SalePrice})$ en el Día 8. |

---

## 4. Auditoría de Valores Faltantes (*Missing Values*)

Registrar todas las variables que presenten al menos 1 valor nulo (`NaN` / `NA`) y clasificar su naturaleza para aplicar la estrategia de imputación correcta dentro del *pipeline*:

| Variable | Cantidad de Nulos | % de Nulos | Naturaleza del Faltante (Estructural vs. Aleatorio) | Estrategia de Imputación Acordada |
| :--- | :--- | :--- | :--- | :--- |
| `[ej. PoolQC]` | `[PENDIENTE]` | `[PENDIENTE]` | Estructural (vivienda sin piscina) | `[PENDIENTE: ej. Categoría "None"]` |
| `[ej. MiscFeature]` | `[PENDIENTE]` | `[PENDIENTE]` | Estructural (sin característica extra) | `[PENDIENTE: ej. Categoría "None"]` |
| `[ej. Alley]` | `[PENDIENTE]` | `[PENDIENTE]` | Estructural (sin acceso por callejón) | `[PENDIENTE: ej. Categoría "None"]` |
| `[ej. Fence]` | `[PENDIENTE]` | `[PENDIENTE]` | Estructural (sin cerca) | `[PENDIENTE: ej. Categoría "None"]` |
| `[ej. FireplaceQu]` | `[PENDIENTE]` | `[PENDIENTE]` | Estructural (0 chimeneas) | `[PENDIENTE: ej. Categoría "None"]` |
| `[ej. LotFrontage]` | `[PENDIENTE]` | `[PENDIENTE]` | Dato faltante real / no registrado | `[PENDIENTE: ej. Mediana por vecindario o global]` |
| `[Completar resto de variables...]` | `[PENDIENTE]` | `[PENDIENTE]` | `[PENDIENTE]` | `[PENDIENTE]` |

---

## 5. Detección Preliminar de Multicolinealidad y Valores Atípicos (*Outliers*)

### A. Pares de Variables con Alta Colinealidad Esperada
Durante el cálculo de la matriz de correlaciones (Etapa 1) y el $\text{VIF}$ en OLS (Etapa 3), prestar especial atención a los siguientes pares redundantes:
1. `GarageCars` vs. `GarageArea` (capacidad vs. superficie del garaje).
2. `GrLivArea` vs. `TotRmsAbvGrd` (superficie habitable vs. total de habitaciones).
3. `TotalBsmtSF` vs. `1stFlrSF` (superficie del sótano vs. superficie del primer piso).
4. `YearBuilt` vs. `GarageYrBlt` (año de construcción de la casa vs. del garaje).

* **Hallazgos reales de correlación ($|r| > 0.80$):** `[PENDIENTE DE EJECUCIÓN]`

### B. Observaciones Atípicas (*Outliers*) Detectadas
En la literatura clásica del dataset Ames Housing, suelen identificarse viviendas con superficie habitable excepcionalmente grande (`GrLivArea > 4,000` pies cuadrados) vendidas a precios anormalmente bajos (ventas parciales o atípicas).
* **Registros atípicos identificados en la gráfica `GrLivArea` vs. `SalePrice`:** `[PENDIENTE DE EJECUCIÓN]`

> **⚠️ Decisión Técnica Pendiente (Acordar en equipo tras ver el EDA):**
> Definir si se conservarán todas las observaciones (para mantener intactas las 1,460 filas y evaluar la robustez de Ridge/Lasso) o si se documentará un criterio estricto de exclusión de *outliers* extremos únicamente sobre el conjunto de entrenamiento.