# Diccionario de datos (dinámico)

Debido a que el esquema del endpoint puede cambiar con actualizaciones en datos.gov.co,
este proyecto genera un diccionario básico desde el archivo descargado.

Puedes inspeccionar nombres y clases de columna con:

```r
x <- readr::read_csv("data/raw/vhn3-kbc6_raw.csv", show_col_types = FALSE)
str(x)
summary(x)
```

## Recomendación

Después de la primera descarga, completar manualmente esta tabla:

| Columna | Tipo | Descripción | Observaciones |
|---|---|---|---|
| (ej.) municipio | character | Municipio de medición | Puede tener valores faltantes |
| (ej.) nivel_v_m | numeric | Nivel de campo medido | Validar unidades |

