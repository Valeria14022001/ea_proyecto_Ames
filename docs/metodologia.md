# Metodología del Proyecto

El desarrollo técnico y estadístico se organiza en siete etapas secuenciales diseñadas para evitar la fuga de información (*data leakage*) y separar adecuadamente la inferencia estadística de la capacidad predictiva.

---

## Etapa 1. Comprensión y Exploración de Datos (EDA)
* **Objetivo:** Conocer la estructura de los datos y detectar problemas que afecten el modelado.
* **Actividades:**
  * Identificar variables numéricas y categóricas y revisar tipos de datos.
  * Analizar patrones y porcentajes de valores faltantes.
  * Examinar la distribución de `SalePrice`.
  * Calcular correlaciones entre variables numéricas e identificar variables redundantes.
* **Entregables visuales y tabulares:** Tabla descriptiva, matriz de correlaciones de variables relevantes, histograma y boxplot de `SalePrice`, y gráfica de dispersión de `SalePrice` frente a superficie habitable.

---

## Etapa 2. Limpieza y Preparación
* **Objetivo:** Transformar los datos para el modelado estadístico de forma reproducible y sin fuga de información.
* **Partición de datos:** División previa a cualquier transformación en **80% entrenamiento** ($\approx 1,168$ observaciones) y **20% prueba** ($\approx 292$ observaciones).
* **Flujo de preprocesamiento (Pipeline):** Ajustado exclusivamente sobre el conjunto de entrenamiento (y dentro de cada pliegue de validación cruzada):
  1. Imputación de valores faltantes.
  2. Codificación de variables categóricas mediante *One-Hot Encoding*.
  3. Estandarización de variables numéricas (indispensable para Ridge y Lasso).

> **⚠️ Decisiones Técnicas Pendientes (A acordar con el compañero de equipo):**
> * **Semilla aleatoria (`random_state`):** Definir el número entero fijo para garantizar la reproducibilidad de la partición y la validación cruzada.
> * **Estrategias de imputación:** Acordar el método exacto para variables numéricas (ej. media, mediana) y categóricas (ej. moda, categoría "Ninguno/Ausente" según el diccionario de datos de Ames).
> * **Manejo de colinealidad perfecta en One-Hot Encoding:** Definir si se eliminará una categoría base (`drop_first`) para evitar la trampa de las variables ficticias en OLS.

---

## Etapa 3. Regresión Lineal Múltiple (OLS)
* **Objetivo:** Establecer el modelo estadístico de referencia e interpretar asociaciones.
* **Formulación del modelo:**
  $$Y_i = \beta_0 + \sum_{j=1}^{p} \beta_j X_{ij} + \varepsilon_i$$
  Donde $Y_i$ es el precio de venta, $X_{ij}$ las características de la vivienda, $\beta_j$ los coeficientes y $\varepsilon_i$ el término de error.
* **Análisis requeridos:**
  * Estimación de coeficientes, significancia estadística ($p$-valores) e intervalos de confianza.
  * Coeficiente de determinación ($R^2$ y $R^2$ ajustado).
  * Diagnóstico de supuestos: análisis de residuos, pruebas/gráficas de heterocedasticidad y detección de multicolinealidad mediante el Factor de Inflación de la Varianza ($\text{VIF}$).
* **Regla metodológica:** Los coeficientes se interpretarán estrictamente como asociaciones estadísticas (no causalidad). La inferencia clásica se aplicará sobre un modelo previamente especificado, documentando las limitaciones de los $p$-valores tras procesos de selección de variables.

---

## Etapa 4. Regularización: Ridge y Lasso
* **Objetivo:** Evaluar el efecto de la penalización sobre la estabilidad de los coeficientes, la multicolinealidad y la selección de variables.
* **Modelos:**
  * **Ridge ($L_2$):** Minimiza la suma de residuos al cuadrado más una penalización cuadrática sobre los coeficientes:
    $$\hat{\beta}_{\text{Ridge}} = \arg\min_{\beta} \left[ \sum_{i=1}^{n}(y_i - \hat{y}_i)^2 + \lambda \sum_{j=1}^{p} \beta_j^2 \right]$$
  * **Lasso ($L_1$):** Minimiza la suma de residuos al cuadrado más una penalización sobre el valor absoluto, permitiendo llevar coeficientes exactamente a cero:
    $$\hat{\beta}_{\text{Lasso}} = \arg\min_{\beta} \left[ \sum_{i=1}^{n}(y_i - \hat{y}_i)^2 + \lambda \sum_{j=1}^{p} |\beta_j| \right]$$
* **Selección de hiperparámetros:** El parámetro $\lambda$ se seleccionará mediante **validación cruzada de 5 particiones ($5\text{-fold CV}$)** exclusivamente dentro del conjunto de entrenamiento.
* **Experimentos:** Comparación de magnitud de coeficientes (OLS vs. Ridge vs. Lasso), trayectorias de regularización al variar $\lambda$ y conteo de variables retenidas por Lasso.

> **⚠️ Decisiones Técnicas Pendientes (A acordar con el compañero de equipo):**
> * **Grilla de valores para $\lambda$:** Definir el rango y escala (ej. logarítmica) de hiperparámetros $\lambda$ a explorar en validación cruzada.
> * **Estandarización en OLS:** Acordar si OLS se ajustará con variables estandarizadas (para comparar directamente la magnitud de sus coeficientes con Ridge y Lasso) o en escala original (para interpretación monetaria directa), o ambos.

---

## Etapa 5. Validación y Comparación
* **Objetivo:** Evaluar el desempeño predictivo bajo igualdad de condiciones sobre el conjunto de prueba independiente (20%).
* **Métricas principales:**

| Métrica | Fórmula / Concepto | Interpretación |
| :--- | :--- | :--- |
| **MAE** | Error Absoluto Medio | Error promedio en unidades monetarias originales |
| **RMSE** | Raíz del Error Cuadrático Medio | Penaliza con mayor peso los errores grandes |
| **$R^2$** | Coeficiente de Determinación | Proporción de la variabilidad explicada por el modelo |

* **Escala de la variable objetivo:** Se utilizará `SalePrice` en su escala original como referencia principal. Si el EDA muestra fuerte asimetría, se podrá realizar un experimento de sensibilidad con $\log(1 + \text{SalePrice})$, reportando sus métricas por separado sin mezclar escalas.
* Se reportará tanto el desempeño en el conjunto de prueba como la media y desviación estándar de las métricas en la validación cruzada.

---

## Etapa 6. Análisis Estadístico e Interpretación (y Complemento PCA)
* Integración de hallazgos respondiendo: qué variables son más relevantes, cómo mitigó Ridge la inestabilidad por multicolinealidad, cuántas variables descartó Lasso y cuál es el balance entre interpretabilidad y error predictivo.
* **Complemento opcional (PCA):** Únicamente si los tres modelos principales están concluidos, se aplicará Análisis de Componentes Principales sobre los predictores numéricos estandarizados para analizar la varianza explicada (integrado dentro del *pipeline* si se usa para predicción).

---

## Etapa 7. Conclusiones y Defensa
* Síntesis de resultados diferenciando el mejor modelo explicativo, el mejor modelo predictivo, el más parsimonioso y las limitaciones derivadas del tamaño muestral ($n = 1,460$) y los supuestos lineales.

### Estructura de Repositorio Sugerida
```text
Proyecto_Estadistica_Avanzada/
├── data/           # Dataset original y datos procesados
├── notebooks/      # Exploración, OLS, Ridge y Lasso
├── src/            # Funciones de preprocesamiento, entrenamiento y evaluación
├── results/        # Gráficas, métricas, coeficientes y tablas
├── presentation/   # Diapositivas y material para la defensa
├── informe_final.pdf
└── README.md
```

---

## ℹ️ Información Faltante en la Metodología
* **Diccionario oficial de variables del dataset específico:** No se incluye el listado detallado de las ~80 variables de Ames Housing ni las reglas de negocio específicas de cada columna (necesario para distinguir entre datos faltantes reales y ausencia de una característica, como "sin sótano" o "sin garaje").
* **Criterio de selección de variables para OLS inferencial:** No se ha definido qué subconjunto de variables se usará para el modelo OLS inferencial en caso de que el *One-Hot Encoding* genere demasiadas columnas frente a las 1,168 observaciones de entrenamiento (lo cual afectaría el cálculo de $\text{VIF}$ y grados de libertad).