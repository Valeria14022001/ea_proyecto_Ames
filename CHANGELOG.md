# Registro de Cambios (`CHANGELOG.md`)

Todos los cambios relevantes en la estructura, documentación, decisiones metodológicas y código del proyecto se registran cronológicamente en este archivo.

## [0.2.0] - 2026-12-01
### Cambiado
- **Migración completa de Python a R:** Se sustituyó la especificación preliminar basada en Python (`pandas`, `scikit-learn`, `statsmodels`, `kagglehub`) por un flujo reproducible en R (`tidyverse`, `recipes`, `rsample`, `glmnet`, `car`, `broom`, `renv`, `quarto`).
- **Sustitución de gestión de dependencias:** Se eliminó `requirements.txt` y se adoptó `renv` (`renv.lock`) para el control exacto de versiones de paquetes en R.
- **Ajuste de partición y dimensiones de datos:** Tras auditar el archivo comprimido local, se documentó el uso de `train.csv` ($n = 2,197$, 75%) para entrenamiento y validación cruzada de 5 particiones, y de `test.csv` + `target.csv` ($n = 733$, 25%, unidos por `Order`) como conjunto de prueba independiente, en lugar de la partición 80/20 sobre 1,460 filas indicada inicialmente.
- **Cronograma definitivo:** Se ajustó el plan de trabajo al calendario real del **1 al 7 de diciembre de 2026** para dos integrantes.

### Añadido
- Documentación completa en `data/README.md`, `CONTRIBUTING.md` y `docs/referencias.bib`.
- Reglas de exclusión específicas para R, `renv`, Quarto y archivos CSV crudos en `.gitignore`.

## [0.1.0] - 2026-11-30
### Añadido
- Estructura inicial del repositorio `ea_proyecto_Ames` con borradores preliminares de `README.md`, `data/data_audit.md`, `docs/metodologia.md`, `docs/propuesta_proyecto.md` y `docs/diccionario_de_variables.md`.