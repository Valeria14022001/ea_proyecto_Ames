# Cronograma de Trabajo (1 al 7 de diciembre de 2026)

## 1. Capacidad y distribución del equipo
- **Ventana de trabajo:** Martes 1 de diciembre al lunes 7 de diciembre de 2026 (7 días calendario).
- **Integrantes:** 2 
- **Carga equilibrada:** ~2.0 horas diarias por integrante.
- **Priorización:** Los tres modelos obligatorios (**OLS**, **Ridge** y **Lasso**), la validación cruzada de 5 particiones y la evaluación en prueba (`test.csv` + `target.csv`) tienen prioridad absoluta. Los complementos (análisis de sensibilidad con $\log(\text{SalePrice})$ o PCA) se ejecutarán **únicamente** si los modelos principales y sus tablas comparativas quedan terminados antes del sábado 5 de diciembre.

## 2. Matriz de responsabilidades e integración

| Bloque / Actividad | Integrante A | Integrante B | Responsable de integración | Horas estimadas |
| :--- | :--- | :--- | :--- | :---: |
| **0. Estructura R, `renv` y documentación base** | Configura estructura de carpetas, `.gitignore` y `renv.lock` | Actualiza `data/README.md`, `CONTRIBUTING.md` y acuerda semilla/receta | **Integrante A** (revisa B) | 1.5 h / 1.5 h |
| **1. Auditoría y EDA (`R/01_eda.R`)** | Analiza `SalePrice`, patrones de `NA` y completa `data_audit.md` | Analiza correlaciones, colinealidad, *outliers* y `diccionario_de_variables.md` | **Integrante B** (revisa A) | 2.0 h / 2.0 h |
| **2. Preprocesamiento sin fuga (`R/02_preprocessing.R`)** | Programa receta `recipes` (imputación, *dummies*, estandarización) | Audita ausencia de fuga de datos y valida `bake()` sobre `test.csv` | **Integrante A** (revisa B) | 1.5 h / 1.5 h |
| **3. Regresión OLS (`R/03_ols.R`)** | Ajusta OLS, extrae coeficientes, IC 95%, diagnóstico de residuos y VIF | Revisa supuestos de Gauss-Markov, limitaciones inferenciales y tablas OLS | **Integrante A** (revisa B) | 2.5 h / 1.5 h |
| **4. Regularización (`R/04_regularization.R`)** | Revisa trayectorias y compara estabilidad de coeficientes vs. OLS | Implementa $5\text{-fold CV}$, Ridge y Lasso (`glmnet`), selección de $\lambda$ | **Integrante B** (revisa A) | 1.5 h / 2.5 h |
| **5. Evaluación en Test (`R/05_evaluation.R`)** | Verifica cruce `test.csv` + `target.csv` y métricas de OLS | Ejecuta evaluación conjunta y genera tabla maestra MAE, RMSE, $R^2$ | **Integrante B** (revisa A) | 1.5 h / 1.5 h |
| **6. Informe, presentación y defensa** | Redacta Introducción, Datos, Metodología y OLS; prepara bloque datos/OLS | Redacta Ridge/Lasso, Comparación y Conclusiones; elabora slides y ensayo | **Ambos (A: informe / B: slides)** | 3.5 h / 3.5 h |
| **Total estimado** | **14.0 horas** | **14.0 horas** | **Equilibrado** | **14.0 h / 14.0 h** |

## 3. Plan diario detallado y ruta crítica

**Ruta crítica:** `Entorno R y auditoría (Mar 1)` $\rightarrow$ `EDA (Mié 2)` $\rightarrow$ `Pipeline sin fuga (Jue 3)` $\rightarrow$ `OLS + Ridge/Lasso en CV-5 (Vie 4)` $\rightarrow$ `Evaluación en Test (Sáb 5)` $\rightarrow$ `Informe y slides (Dom 6)` $\rightarrow$ `Ensayo de defensa (Lun 7)`.

| Fecha | Etapa | Actividades específicas | Responsables | Tiempo est. | Dependencias | Entregable y criterio de finalización |
| :--- | :--- | :--- | :--- | :---: | :--- | :--- |
| **Mar 1 dic** | Preparación y Etapa 1 | Crear carpetas del proyecto, inicializar `renv`, verificar lectura de los 4 CSV y completar secciones pendientes de `data/data_audit.md`. | A y B | 2.0 h c/u | Documentación aprobada | `renv.lock` creado y `data_audit.md` con estadísticos descriptivos reales. |
| **Mié 2 dic** | Etapa 1 | Ejecutar `R/01_eda.R`: distribución de `SalePrice`, gráfica de faltantes, matriz de correlación y dispersión `Gr Liv Area` vs. `SalePrice`; cerrar `diccionario_de_variables.md`. | A (univariado/`NA`) y B (correlaciones/diccionario) | 2.0 h c/u | Auditoría del Mar 1 | `R/01_eda.R` corriendo sin error y figuras descriptivas en `results/figures/`. |
| **Jue 3 dic** | Etapa 2 y arranque Etapas 3–4 | Implementar y auditar `R/02_preprocessing.R` con `recipes` ajustado solo en `train.csv`; preparar estructura base de `03_ols.R` y `04_regularization.R`. | A (receta) y B (auditoría de fuga) | 2.0 h c/u | EDA del Mié 2 | `R/02_preprocessing.R` validado: cero `NA` residuales y cero fuga de datos. |
| **Vie 4 dic** | Etapas 3 y 4 | Completar `R/03_ols.R` (coeficientes, IC, residuos, VIF) y `R/04_regularization.R` (Ridge y Lasso con $5\text{-fold CV}$, selección de $\lambda_{\min}$ y $\lambda_{1\text{se}}$). | A (OLS) y B (Ridge/Lasso) | 2.0 h c/u | Pipeline del Jue 3 | Los 3 modelos entrenados sobre idénticas 5 particiones de `train.csv`. |
| **Sáb 5 dic** | Etapa 5 (Hito técnico) y arranque Etapa 7 | Ejecutar `R/05_evaluation.R` sobre `test.csv` + `target.csv`; generar tabla maestra MAE/RMSE/$R^2$ y comparación de coeficientes; iniciar redacción de `informe_final.qmd`. *(Opcional solo si sobra tiempo: sensibilidad $\log$ o PCA).* | B (evaluación) y A (comparación + inicio informe) | 2.5 h c/u | Modelos del Vie 4 | Tabla maestra CV vs. Test guardada en `results/tables/` antes de cualquier complemento. |
| **Dom 6 dic** | Etapas 6 y 7 | Redactar discusión estadística, respuestas a las 5 preguntas de investigación y limitaciones; compilar `informe_final.pdf`; elaborar diapositivas en `presentation/`. | A (informe) y B (presentación y revisión) | 2.5 h c/u | Resultados del Sáb 5 | `reports/informe_final.pdf` compilado sin errores y presentación lista. |
| **Lun 7 dic** | Etapa 7 (Entrega y defensa) | **Congelar código**; verificar ejecución limpia de punta a punta; ensayar exposición (12–15 min) y banco de preguntas críticas; entregar. | A y B | 1.5 h c/u | Informe y slides del Dom 6 | Repositorio etiquetado y ambos integrantes listos para defender todo el proyecto. |

## 4. Contingencia ante retrasos
Si surge algún atraso entre el miércoles 2 y el viernes 4 de diciembre, se **descartan inmediatamente** PCA y la transformación logarítmica de `SalePrice`, se acota el diagnóstico de OLS a residuos y VIF esencial, y se preserva íntegro el bloque del sábado 5 (evaluación en prueba) y domingo 6 (informe y presentación).