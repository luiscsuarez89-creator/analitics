#!/usr/bin/env Rscript

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(stringr)
})

in_path <- "data/raw/vhn3-kbc6_raw.csv"
out_path <- "data/processed/vhn3-kbc6_clean.csv"

if (!file.exists(in_path)) {
  stop(sprintf("No existe el archivo de entrada: %s", in_path))
}

df <- read_csv(in_path, show_col_types = FALSE)

clean_character <- function(x) {
  x |>
    str_trim() |>
    na_if("") |>
    na_if("NA") |>
    na_if("N/A") |>
    na_if("null")
}

# Limpieza de texto base
for (nm in names(df)) {
  if (is.character(df[[nm]])) {
    df[[nm]] <- clean_character(df[[nm]])
  }
}

# Intento de parseo numérico en columnas de texto con alta proporción convertible
for (nm in names(df)) {
  if (is.character(df[[nm]])) {
    parsed <- parse_number(df[[nm]], locale = locale(decimal_mark = ".", grouping_mark = ","))
    ratio_ok <- mean(!is.na(parsed) == !is.na(df[[nm]]), na.rm = TRUE)
    if (!is.nan(ratio_ok) && ratio_ok > 0.75) {
      df[[nm]] <- parsed
    }
  }
}

# Intento de parseo de fechas
for (nm in names(df)) {
  if (is.character(df[[nm]])) {
    dt <- suppressWarnings(parse_datetime(df[[nm]]))
    ratio_dt <- mean(!is.na(dt), na.rm = TRUE)
    if (!is.nan(ratio_dt) && ratio_dt > 0.75) {
      df[[nm]] <- as.Date(dt)
    }
  }
}

dir.create("data/processed", recursive = TRUE, showWarnings = FALSE)
write_csv(df, out_path, na = "")

message(sprintf("OK: datos limpios guardados en %s", out_path))
message(sprintf("Filas: %s | Columnas: %s", nrow(df), ncol(df)))
