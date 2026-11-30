# Propuesta del Proyecto: Estadística Avanzada

## 1. Definición del Proyecto
**Título:** Análisis estadístico y predicción de precios de viviendas mediante modelos de regresión múltiple y regularización.

* **Dataset:** Ames Housing (1,460 observaciones del conjunto de entrenamiento). *(⚠️ **Decisiones técnicas pendientes:** Definir la fuente exacta de descarga y versión específica del archivo).*
* **Variable objetivo:** `SalePrice`.
* **Enfoque dual:**
  1. **Explicación estadística:** Comprender qué características de una vivienda están asociadas con su precio y cómo se comportan los coeficientes de los modelos.
  2. **Predicción:** Evaluar qué tan bien pueden estimarse los precios de viviendas que el modelo no ha observado.

### Planteamiento del Problema
Determinar en qué medida las características de una vivienda permiten explicar y predecir su precio de venta, considerando la multicolinealidad, la dimensionalidad y la posible complejidad de las relaciones entre variables.

---

## 2. Objetivos

### Objetivo General
Construir, analizar y comparar modelos estadísticos de regresión múltiple y regularización para explicar y predecir los precios de viviendas, evaluando su capacidad de generalización, la influencia de las variables explicativas y las ventajas y limitaciones de cada enfoque.

### Objetivos Específicos
1. Realizar un análisis exploratorio para identificar las características principales del conjunto de datos y su relación con el precio de venta.
2. Construir un modelo de regresión lineal múltiple e interpretar sus coeficientes, supuestos y limitaciones.
3. Aplicar Ridge y Lasso para estudiar los efectos de la regularización sobre los coeficientes y la selección de variables.
4. Evaluar la capacidad predictiva de los modelos mediante validación cruzada y un conjunto de prueba independiente.
5. Comparar los resultados desde las perspectivas estadística y predictiva, identificando las ventajas y limitaciones de cada método.

---

## 3. Preguntas de Investigación
Estas preguntas servirán como hilo conductor del análisis y la defensa:
1. ¿Qué características de una vivienda presentan mayor asociación con su precio de venta?
2. ¿Cómo afecta la multicolinealidad a la regresión lineal múltiple?
3. ¿En qué medida Ridge y Lasso mejoran la estabilidad y capacidad predictiva?
4. ¿Existe un compromiso entre interpretabilidad y precisión predictiva?
5. ¿Cuál de los modelos presenta mejor desempeño ante datos no utilizados durante el entrenamiento?

---

## 4. Delimitación del Alcance

Dado el plazo de entrega (10 días), el proyecto se centrará en la comparación profunda entre **OLS, Ridge y Lasso**, evitando abarcar demasiados algoritmos en detrimento de la calidad estadística.

| Método o Técnica | Prioridad | Propósito |
| :--- | :--- | :--- |
| **Regresión lineal múltiple (OLS)** | Obligatorio | Modelo base, interpretación e inferencia |
| **Ridge ($L_2$)** | Obligatorio | Regularización y control de multicolinealidad |
| **Lasso ($L_1$)** | Obligatorio | Regularización y selección de variables |
| **Validación cruzada** | Obligatorio | Selección de hiperparámetros y evaluación |
| **Diagnóstico de residuos** | Obligatorio | Evaluación de supuestos del modelo |
| **PCA** | Complementario | Reducción de dimensionalidad (solo si los 3 modelos base están listos) |
| **Regresión polinomial o splines** | Fuera del alcance | Introduciría complejidad adicional innecesaria |
| **GLM con distribución Gamma** | Fuera del alcance | No es indispensable para responder las preguntas centrales |

### Correspondencia con el Programa de Estudios (`estadisticaAvanzada_LCD202.pdf`)
* **Unidad I (Aprendizaje estadístico en altas dimensiones):** PCA (complementario) y discusión de dimensionalidad.
* **Unidad II (Regresión múltiple):** OLS, interpretación, pruebas de hipótesis y validación cruzada.
* **Unidad III (Mínimos cuadrados penalizados):** Ridge, Lasso y selección de parámetros ($\lambda$).
* **Unidad IV (Modelos lineales generalizados):** No se implementará; se justificará su delimitación.
* **Unidad V (Inferencia estadística en altas dimensiones):** Inferencia en el modelo OLS y discusión de las limitaciones inferenciales en modelos penalizados.

---

## 5. Control de Información y Decisiones Pendientes

### ⚠️ Leyenda: Decisiones Técnicas Pendientes (A resolver en equipo)
* **Versión del dataset y variables:** Confirmar la fuente exacta de descarga del dataset *Ames Housing* y acordar si se utilizarán todas las variables disponibles o un subconjunto previamente especificado para la inferencia de OLS.
* **Lenguaje y herramientas de programación:** No se especifica en la documentación base si el proyecto se desarrollará en Python, R u otro entorno.

### ℹ️ Información Faltante (No proporcionada en el documento base)
* **Datos institucionales:** Nombre de la institución educativa, nombre de los integrantes del equipo, nombre del docente y grupo.
* **Lineamientos oficiales de entrega:** Rúbrica oficial de evaluación de la asignatura, formato exacto exigido por el profesor para el informe (`informe_final.pdf`) y duración oficial asignada por el docente para la exposición (el documento sugiere 12-15 minutos de forma provisional).