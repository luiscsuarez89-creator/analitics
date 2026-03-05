# Proyecto R: Análisis de mediciones de exposición a campos electromagnéticos (vhn3-kbc6)

Este proyecto descarga y analiza el conjunto de datos público de **datos.gov.co**:

- Dataset: `vhn3-kbc6`
- Endpoint (SODA v3): `https://www.datos.gov.co/api/v3/views/vhn3-kbc6/query.json`
- Header requerido: `X-App-Token: F5X1iif1iZrvHH3CvjP5Box2a`

## Objetivo

Automatizar un flujo completo en R para:

1. Conectarse por API al dataset.
2. Descargar y guardar una copia local de datos crudos.
3. Limpiar tipos de datos (numéricos, fecha y texto).
4. Generar estadísticas descriptivas básicas.
5. Crear gráficos:
   - Barras
   - Pie (torta)
   - Caja y bigotes

## Estructura del proyecto

```text
.
├── R/
│   ├── 01_fetch_data.R
│   ├── 02_clean_data.R
│   ├── 03_analyze_and_plot.R
│   └── run_pipeline.R
├── data/
│   ├── raw/
│   └── processed/
├── docs/
│   └── data_dictionary.md
├── outputs/
│   ├── summary_stats.csv
│   └── plots/
├── postman/
│   └── datos_gov_co_vhn3-kbc6.postman_collection.json
└── README.md
```

## Requisitos

- R >= 4.1
- Paquetes: `httr2`, `jsonlite`, `dplyr`, `readr`, `stringr`, `ggplot2`, `scales`, `tidyr`, `forcats`

Instalación rápida:

```r
install.packages(c(
  "httr2", "jsonlite", "dplyr", "readr", "stringr",
  "ggplot2", "scales", "tidyr", "forcats"
))
```

## Ejecución

### Opción 1: pipeline completo

```bash
Rscript R/run_pipeline.R
```

### Opción 2: paso a paso

```bash
Rscript R/01_fetch_data.R
Rscript R/02_clean_data.R
Rscript R/03_analyze_and_plot.R
```

## Configuración de token

Por defecto el script usa:

- `F5X1iif1iZrvHH3CvjP5Box2a`

Si deseas cambiarlo, exporta variable de entorno antes de correr:

```bash
export DATOS_GOV_APP_TOKEN="TU_TOKEN"
```

## Salidas

- `data/raw/vhn3-kbc6_raw.csv`: datos crudos descargados.
- `data/processed/vhn3-kbc6_clean.csv`: datos procesados.
- `outputs/summary_stats.csv`: resumen estadístico de columnas numéricas.
- `outputs/plots/bar_chart.png`
- `outputs/plots/pie_chart.png`
- `outputs/plots/boxplot.png`

## Nota técnica

El script detecta dinámicamente columnas categóricas y numéricas para funcionar incluso si el esquema del dataset cambia.
