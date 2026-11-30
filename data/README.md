# Estadística Avanzada - Ames Housing

## Descripción
Proyecto final de la unidad de aprendizaje **Estadística Avanzada**.

Análisis estadístico y predicción de precios de viviendas mediante modelos de regresión múltiple y regularización.

## Objetivos
- Analizar las características del dataset Ames Housing.
- Construir un modelo de regresión lineal múltiple (OLS).
- Aplicar modelos de regularización Ridge ($L_2$) y Lasso ($L_1$).
- Comparar la capacidad explicativa y predictiva de los enfoques.
- Evaluar la generalización mediante validación cruzada y conjunto de prueba independiente.

## Dataset
* **Fuente:** Ames Housing - Kaggle (`marcopale/housing`).
* **Archivo principal:** `train.csv` (a confirmar nombre exacto tras la descarga).
* **Número de observaciones:** 1,460.

> **Nota:** Los datos originales y procesados no se almacenan en el repositorio por control de versiones. Consultar `data/README.md` (o la sección de descarga) para obtener las instrucciones de descarga mediante `kagglehub`.

## Tecnologías
- Python
- Pandas
- NumPy
- SciPy
- Scikit-learn
- Statsmodels
- Matplotlib
- Seaborn
- Jupyter / IPykernel

## Instalación
1. Clonar el repositorio:
   ```bash
   git clone <URL_DEL_REPOSITORIO>
   cd Proyecto_Estadistica_Avanzada
   ```
2. Crear y activar un entorno virtual:
   ```bash
   python -m venv .venv
   # En Windows: .venv\Scripts\activate
   # En Linux/macOS: source .venv/bin/activate
   ```
3. Instalar las dependencias listadas en `requirements.txt`:
   ```bash
   pip install -r requirements.txt
   ```
4. Descargar los datos siguiendo las instrucciones en `data/README.md`.

## Estructura
Consultar la estructura de directorios del proyecto:
```text
Proyecto_Estadistica_Avanzada/
├── data/               # Datos crudos y procesados (ignorados por Git)
│   ├── raw/
│   └── processed/
├── notebooks/          # Notebooks de exploración y modelado
├── src/                # Scripts modulares
├── results/            # Gráficas, tablas y métricas
├── presentation/       # Material de defensa
├── .gitignore
├── requirements.txt
└── README.md
```

## Colaboración
Las contribuciones se realizan mediante ramas de trabajo (*feature branches*) y **Pull Requests (PR)**. No se deben incorporar cambios directamente a la rama `main`.

## Estado
* **Fase actual:** Etapa 1 — Exploración y auditoría de datos.