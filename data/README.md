# Documentación de Datos (`data/README.md`)

## 1. Origen y ubicación
Los archivos de datos del proyecto corresponden al conjunto **Ames Housing**. Los
tres CSV necesarios para ejecutar el proyecto se versionan en `data/raw/` y deben
mantenerse **intactos (modo solo lectura)**.

## 2. Inventario verificado de archivos

| Archivo | Filas | Columnas | Contenido y rol en el proyecto |
| :--- | :---: | :---: | :--- |
| `data/raw/train.csv` | 2,197 | 82 | Conjunto de entrenamiento (75.0%). Incluye `Order`, `PID`, 79 variables explicativas y `SalePrice` (0 nulos). Se usa para EDA, ajuste del pipeline de preprocesamiento, $5\text{-fold CV}$ y entrenamiento de OLS, Ridge y Lasso. |
| `data/raw/test.csv` | 733 | 81 | Conjunto de prueba (25.0%). Incluye `Order`, `PID` y las 79 variables explicativas, **sin** la columna `SalePrice`. |
| `data/raw/target.csv` | 733 | 2 | Contiene únicamente `Order` y `SalePrice` (0 nulos) correspondientes exactamente a las 733 observaciones de `test.csv`. Se utiliza **exclusivamente en `R/05_evaluation.R`** para medir el desempeño predictivo final. |
| `data/raw/AmesHousing.csv` | 2,930 | 82 | Respaldo opcional del conjunto completo. No se requiere para ejecutar el proyecto y no se usa para re-particionar. |

## 3. Reglas estrictas de manejo de datos
1. **No sobrescribir ni editar manualmente** ningún archivo `.csv` dentro de `data/raw/`.
2. **Identificadores excluidos del modelado:** Las columnas `Order` y `PID` son claves de registro/catastro; se conservan para trazar observaciones y unir `test.csv` con `target.csv`, pero **no** entran como predictores en los modelos.
3. **Nombres de columnas con espacios:** Los archivos CSV conservan espacios en los nombres originales (ej. `Gr Liv Area`, `Lot Frontage`, `MS SubClass`). En R deben leerse respetando los nombres originales (`readr::read_csv()`) y documentarse con exactitud.
4. **Control de versiones:** `train.csv`, `test.csv` y `target.csv` se conservan
   bajo control de versiones porque son requisitos de ejecución. El respaldo
   opcional `AmesHousing.csv` permanece excluido en `.gitignore`.
