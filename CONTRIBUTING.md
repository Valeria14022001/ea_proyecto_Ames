# Guía de Colaboración (`CONTRIBUTING.md`)

## 1. Reglas de Git y GitHub
1. **Protección de `main`:** Nunca realizar `git push` directo sobre `main`. Todo cambio entra mediante **Pull Request (PR)**.
2. **Convención de ramas:**
   - `docs/planificacion`: actualización de documentos base y configuración del entorno.
   - `feature/eda-prep`: desarrollo de `R/01_eda.R` y `R/02_preprocessing.R`.
   - `feature/ols`: desarrollo de `R/03_ols.R`.
   - `feature/ridge-lasso-eval`: desarrollo de `R/04_regularization.R` y `R/05_evaluation.R`.
   - `docs/informe-defensa`: redacción de `reports/informe_final.qmd` y presentación.
3. **Convención de commits:** Usar prefijos claros y descriptivos:
   - `docs:` cambios en documentación o informe.
   - `feat:` implementación de scripts, funciones o análisis nuevos.
   - `fix:` corrección de errores de código, fórmulas o rutas.
   - `chore:` configuración de `renv`, `.gitignore` o limpieza de archivos.

## 2. Revisión cruzada obligatoria
Antes de aprobar e integrar un PR a `main`, el compañero revisor debe verificar:
- Que el script se ejecute desde una sesión limpia de R usando rutas relativas (`here::here()`).
- Que no existan rutas absolutas ni modificaciones sobre `data/raw/*.csv`.
- Que no haya fuga de información (`test.csv` y `target.csv` no se usan en preprocesamiento ni en selección de $\lambda$).
- Que las tablas y figuras generadas se guarden correctamente en `results/`.

## 3. Regla de congelamiento
A partir del **domingo 6 de diciembre de 2026 (noche)** se congela la incorporación de nuevos métodos o experimentos; el lunes 7 de diciembre se dedica exclusivamente a verificación limpia y ensayo de defensa.