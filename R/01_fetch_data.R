#!/usr/bin/env Rscript

suppressPackageStartupMessages({
  library(httr2)
  library(jsonlite)
  library(dplyr)
  library(readr)
})

base_url <- "https://www.datos.gov.co/api/v3/views/vhn3-kbc6/query.json"
app_token <- Sys.getenv("DATOS_GOV_APP_TOKEN", unset = "F5X1iif1iZrvHH3CvjP5Box2a")

# Limite alto para traer más registros sin paginación manual
query <- list(`$limit` = 50000)

message("Descargando datos desde API...")
req <- request(base_url) |>
  req_url_query(!!!query) |>
  req_headers(`X-App-Token` = app_token)

resp <- req_perform(req)
status <- resp_status(resp)

if (status >= 400) {
  stop(sprintf("Error al consultar API. HTTP status: %s", status))
}

payload <- resp_body_string(resp)
json <- fromJSON(payload, simplifyVector = FALSE)

if (!"data" %in% names(json) || length(json$data) == 0) {
  stop("La respuesta no contiene 'data' o está vacía.")
}

# Estructura SODA v3: data es una lista de filas; columns describe el orden/nombre
column_names <- json$columns$name
if (is.null(column_names) || length(column_names) == 0) {
  # fallback
  column_names <- paste0("col_", seq_along(json$data[[1]]))
}

rows <- lapply(json$data, function(x) {
  as.list(x)
})

df <- bind_rows(rows)

# Ajustar cantidad de columnas al metadato, si coincide
if (ncol(df) == length(column_names)) {
  names(df) <- make.names(column_names, unique = TRUE)
} else {
  names(df) <- make.names(names(df), unique = TRUE)
}

dir.create("data/raw", recursive = TRUE, showWarnings = FALSE)
out_path <- "data/raw/vhn3-kbc6_raw.csv"
write_csv(df, out_path, na = "")

message(sprintf("OK: %s filas descargadas.", nrow(df)))
message(sprintf("Archivo guardado en: %s", out_path))
