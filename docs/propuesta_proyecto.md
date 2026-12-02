# Propuesta del Proyecto Final — Estadística Avanzada

## 1. Planteamiento del Problema
Determinar en qué medida las características estructurales, cualitativas y de ubicación de una vivienda permiten explicar y predecir su precio de venta (`SalePrice`), considerando la presencia de multicolinealidad entre variables de tamaño/capacidad, la alta dimensionalidad resultante de codificar variables categóricas y el compromiso entre interpretabilidad estadística y capacidad de generalización.

## 2. Objetivos

### Objetivo General
Construir, analizar y comparar modelos estadísticos de regresión lineal múltiple (OLS) y regularización (Ridge y Lasso) en R para explicar y predecir los precios de viviendas del conjunto Ames Housing, evaluando su capacidad de generalización, la influencia de las variables explicativas y las ventajas y limitaciones de cada enfoque.

### Objetivos Específicos

**Se pretende primero desarrollar cada quién su parte en los archivos .R por separado, y posteriormente unificar todo en uno de los notebooks, ya sea el .Rmd o el .ipynb**

1. Realizar un análisis exploratorio de datos (EDA) para identificar la estructura, calidad, valores faltantes y relaciones principales de las variables con `SalePrice`.
2. Construir un modelo de regresión lineal múltiple (OLS) e interpretar sus coeficientes, supuestos de diagnóstico, multicolinealidad ($\text{VIF}$) y limitaciones inferenciales.
3. Aplicar regresión Ridge ($L_2$) y Lasso ($L_1$) mediante validación cruzada de 5 particiones para estudiar los efectos de la penalización sobre la estabilidad de los coeficientes y la selección de variables.
4. Evaluar la capacidad predictiva de los tres modelos bajo condiciones equivalentes mediante validación cruzada ($k = 5$) y un conjunto de prueba independiente ($n = 733$).
5. Comparar los resultados desde las perspectivas estadística y predictiva, identificando las ventajas y limitaciones de cada método.

## 3. Preguntas de Investigación
1. ¿Qué características de una vivienda presentan mayor asociación con su precio de venta?
2. ¿Cómo afecta la multicolinealidad a la estimación e inferencia en la regresión lineal múltiple?
3. ¿En qué medida Ridge y Lasso mejoran la estabilidad de los coeficientes y la capacidad predictiva?
4. ¿Existe un compromiso entre interpretabilidad estadística y precisión predictiva?
5. ¿Cuál de los modelos presenta mejor desempeño ante datos no utilizados durante el entrenamiento?

## 4. Delimitación del Alcance y Alineación con el Temario (`docs/temario_estadistica_avanzada.pdf`)
Dado el horizonte de 7 días (1 al 7 de diciembre de 2026), el proyecto se enfoca con rigor en los métodos centrales del programa de estudios:
- **Unidad I (Aprendizaje estadístico en altas dimensiones):** Discusión de dimensionalidad tras codificación de variables categóricas y análisis opcional de varianza explicada mediante PCA.
- **Unidad II (Modelos estadísticos de regresión múltiple):** Regresión lineal múltiple (OLS), pruebas estadísticas, compromiso sesgo-varianza, regresión en cordillera (Ridge) y validación cruzada.
- **Unidad III (Mínimos cuadrados penalizados):** Selección de parámetros de regularización ($\lambda$), penalización $L_1$ (Lasso) y selección de variables.
- **Unidad V (Inferencia estadística en altas dimensiones):** Contraste entre inferencia clásica en OLS y limitaciones inferenciales de los estimadores penalizados.
- **Fuera de alcance:** Regresión polinomial, splines, modelos lineales generalizados (Unidad IV) y algoritmos de Machine Learning ajenos al enfoque lineal regularizado, con el fin de garantizar profundidad estadística y reproducibilidad en el plazo disponible.