#!/usr/bin/env Rscript

scripts <- c(
  "R/01_fetch_data.R",
  "R/02_clean_data.R",
  "R/03_analyze_and_plot.R"
)

for (s in scripts) {
  message(sprintf("Ejecutando %s", s))
  status <- system2("Rscript", s)
  if (status != 0) {
    stop(sprintf("Falló la ejecución de %s con status %s", s, status))
  }
}

message("Pipeline finalizado correctamente.")
