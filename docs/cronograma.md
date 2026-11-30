# Plan de Trabajo y Cronograma Provisional (10 Días)

## 1. Parámetros de Planificación y Capacidad del Equipo
* **Plazo total:** 10 días calendario.
* **Tamaño del equipo:** 2 integrantes (**Integrante A** e **Integrante B**).
* **Disponibilidad:** 1.5 horas diarias por integrante ($3\text{ horas/día}$ en equipo; **$30\text{ horas}$ de esfuerzo total**).
* **Hito crítico (Fecha límite interna):** **Día 7**. Al finalizar el Día 7, los modelos OLS, Ridge y Lasso deben estar completamente implementados, validados y comparados. Los días 8 al 10 se reservan exclusivamente para interpretación profunda, documentación y preparación de la defensa.

### Distribución de Roles por Bloques Metodológicos (Equipo de 2)
* **Integrante A (Bloque Datos e Inferencia Clásica):** Responsable de la exploración de datos (EDA), construcción del *pipeline* de limpieza/preprocesamiento, implementación y diagnóstico de supuestos del modelo OLS ($\text{VIF}$, residuos, heterocedasticidad).
* **Integrante B (Bloque Regularización y Validación):** Responsable de la implementación de Ridge y Lasso, configuración de la validación cruzada ($5\text{-fold CV}$), selección de $\lambda$, evaluación comparativa sobre el conjunto de prueba y experimento complementario de PCA.
* **Responsabilidad compartida:** Definición del acuerdo técnico inicial (Día 1), análisis e interpretación conjunta de resultados, redacción del informe final, armado de diapositivas y ensayo de defensa.

---

## 2. Cronograma Provisional Detallado

> **ℹ️ Nota sobre fechas:** Dado que no se especificó la fecha calendario de inicio ni de entrega, el cronograma se estructura de **Día 1 a Día 10**. Se recomienda asignar las fechas exactas en la primera sesión de trabajo.

| Día | Fase / Bloque | Actividades Integrante A (1.5 h) | Actividades Integrante B (1.5 h) | Entregable / Avance del Día |
| :--- | :--- | :--- | :--- | :--- |
| **Día 1** | **Organización y Acuerdo Técnico** | Descargar dataset, crear estructura de carpetas y revisar tipos de variables. | Redactar documento de especificación técnica (acordar semilla, imputación y métricas). | Repositorio estructurado y acuerdo técnico firmado por ambos. |
| **Día 2** | **Análisis Exploratorio (EDA)** | Analizar valores faltantes, distribución de `SalePrice` (histograma/boxplot) y calidad de datos. | Calcular matriz de correlaciones, detectar variables redundantes y graficar relaciones clave. | Notebook de EDA con gráficas y tabla descriptiva terminadas. |
| **Día 3** | **Preparación y Modelo Base OLS** | Realizar partición 80/20 y programar el *pipeline* de imputación, codificación y estandarización. | Revisar el *pipeline* (verificar cero fuga de datos) y programar el ajuste base de OLS. | *Pipeline* reproducible validado y primer ajuste de OLS ejecutado. |
| **Día 4** | **Diagnóstico OLS e Inicio Ridge** | Extraer coeficientes, $p$-valores, $R^2$, análisis de residuos, heterocedasticidad y $\text{VIF}$. | Implementar modelo Ridge ($L_2$) con validación cruzada de 5 particiones en entrenamiento. | Diagnóstico completo de OLS y modelo Ridge configurado. |
| **Día 5** | **Ajuste Ridge y Modelo Lasso** | Documentar hallazgos de multicolinealidad y limitaciones inferenciales de OLS. | Seleccionar $\lambda$ óptimo para Ridge e implementar modelo Lasso ($L_1$) con $5\text{-fold CV}$. | Modelos Ridge y Lasso entrenados con hiperparámetros seleccionados. |
| **Día 6** | **Selección de Variables y Evaluación** | Extraer y tabular coeficientes de OLS, Ridge y Lasso; contabilizar variables anuladas por Lasso. | Evaluar los 3 modelos en el conjunto de prueba (20%) calculando MAE, RMSE y $R^2$. | Tabla maestra de métricas en prueba y comparación de coeficientes. |
| **Día 7** | **HITO INTERNO: Comparación Integral** | Analizar estabilidad de coeficientes y comportamiento ante multicolinealidad entre modelos. | Verificar consistencia de resultados CV vs. Prueba y generar gráficas comparativas finales. | **Los 3 modelos principales terminados, auditados y comparados.** |
| **Día 8** | **Complementos y Sensibilidad** | Realizar experimento de sensibilidad con $\log(1 + \text{SalePrice})$ si la asimetría lo amerita. | Ejecutar experimento complementario de PCA (varianza explicada) sobre predictores numéricos. | Resultados complementarios documentados (sin alterar modelos base). |
| **Día 9** | **Informe Final y Presentación** | Redactar secciones de Introducción, Metodología y Resultados OLS en `informe_final.pdf`. | Redactar Resultados Ridge/Lasso, Comparación y Conclusiones; estructurar diapositivas. | Borrador completo de `informe_final.pdf` y `presentation/`. |
| **Día 10** | **Revisión Final y Defensa** | Revisar código/notebooks reproducibles y preparar respuestas de defensa (bloque datos/OLS). | Finalizar presentación (12-15 min) y ensayar exposición conjunta y preguntas clave. | **Proyecto empaquetado, verificado (10/10) y listo para defensa.** |

---

## 3. Lista de Verificación de Cierre (Control de Avance)
* [ ] Dataset auditado y análisis exploratorio terminado.
* [ ] Preprocesamiento reproducible sin fuga de información.
* [ ] Modelo OLS implementado y diagnosticado.
* [ ] Ridge implementado y $\lambda$ seleccionado mediante $5\text{-fold CV}$.
* [ ] Lasso implementado y variables seleccionadas analizadas.
* [ ] Validación cruzada de cinco particiones realizada y documentada.
* [ ] Evaluación final sobre conjunto de prueba independiente (20%).
* [ ] Comparación estadística y predictiva documentada.
* [ ] Informe final y presentación terminados.
* [ ] Ambos integrantes dominan y pueden defender todas las decisiones metodológicas.

---

## 4. Control de Información y Decisiones Pendientes

### ⚠️ Decisiones Técnicas Pendientes (A resolver en el Día 1)
* **Asignación definitiva de roles:** Confirmar entre tú y tu compañero quién asume el perfil de **Integrante A** y quién el de **Integrante B**.
* **Sincronización de horarios:** Acordar si trabajarán las 1.5 horas de forma síncrona (en videollamada) o asíncrona mediante repositorio Git/Drive (se recomienda trabajo asíncrono con una revisión rápida de 15 minutos al final de cada día).

### ℹ️ Información Faltante (No proporcionada en el documento base)
* **Fechas calendario exactas:** No se indicó la fecha exacta de inicio ni la fecha/hora límite oficial de entrega para mapear los días 1 al 10 en el calendario.
* **Nombres de los integrantes:** No se proporcionaron los nombres para asignarlos directamente en la tabla de responsabilidades.