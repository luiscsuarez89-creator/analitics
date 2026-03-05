#!/usr/bin/env Rscript

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(ggplot2)
  library(forcats)
  library(scales)
})

in_path <- "data/processed/vhn3-kbc6_clean.csv"
if (!file.exists(in_path)) {
  stop(sprintf("No existe el archivo de entrada: %s", in_path))
}

dir.create("outputs/plots", recursive = TRUE, showWarnings = FALSE)

df <- read_csv(in_path, show_col_types = FALSE)

numeric_cols <- names(df)[sapply(df, is.numeric)]
char_cols <- names(df)[sapply(df, function(x) is.character(x) || is.factor(x))]

# 1) Estadística descriptiva
if (length(numeric_cols) > 0) {
  stats <- lapply(numeric_cols, function(nm) {
    x <- df[[nm]]
    tibble(
      variable = nm,
      n = sum(!is.na(x)),
      missing = sum(is.na(x)),
      mean = mean(x, na.rm = TRUE),
      sd = sd(x, na.rm = TRUE),
      min = min(x, na.rm = TRUE),
      q25 = quantile(x, 0.25, na.rm = TRUE),
      median = median(x, na.rm = TRUE),
      q75 = quantile(x, 0.75, na.rm = TRUE),
      max = max(x, na.rm = TRUE)
    )
  }) |> bind_rows()

  write_csv(stats, "outputs/summary_stats.csv", na = "")
  message("Resumen estadístico exportado a outputs/summary_stats.csv")
} else {
  message("No se detectaron columnas numéricas para resumen estadístico.")
}

# Selección automática de columnas para gráficos
cat_col <- NULL
if (length(char_cols) > 0) {
  uniq_counts <- sapply(char_cols, function(nm) n_distinct(df[[nm]], na.rm = TRUE))
  # Preferir una categórica con 2-15 categorías
  candidate <- names(uniq_counts[uniq_counts >= 2 & uniq_counts <= 15])
  cat_col <- if (length(candidate) > 0) candidate[1] else char_cols[which.min(uniq_counts)]
}

num_col <- if (length(numeric_cols) > 0) numeric_cols[1] else NULL

# 2) Gráfico de barras
if (!is.null(cat_col)) {
  bar_df <- df |>
    filter(!is.na(.data[[cat_col]])) |>
    count(.data[[cat_col]], sort = TRUE) |>
    slice_head(n = 10)

  p_bar <- ggplot(bar_df, aes(x = fct_reorder(.data[[cat_col]], n), y = n)) +
    geom_col(fill = "#2C7FB8") +
    coord_flip() +
    labs(
      title = sprintf("Top categorías en %s", cat_col),
      x = cat_col,
      y = "Frecuencia"
    ) +
    theme_minimal(base_size = 12)

  ggsave("outputs/plots/bar_chart.png", p_bar, width = 10, height = 6, dpi = 150)
  message("Gráfico de barras: outputs/plots/bar_chart.png")
}

# 3) Gráfico de pie
if (!is.null(cat_col)) {
  pie_df <- df |>
    filter(!is.na(.data[[cat_col]])) |>
    count(.data[[cat_col]], sort = TRUE) |>
    mutate(prop = n / sum(n)) |>
    slice_head(n = 8)

  p_pie <- ggplot(pie_df, aes(x = "", y = prop, fill = .data[[cat_col]])) +
    geom_col(width = 1, color = "white") +
    coord_polar(theta = "y") +
    scale_y_continuous(labels = percent_format()) +
    labs(
      title = sprintf("Participación por categoría (%s)", cat_col),
      fill = cat_col,
      x = NULL,
      y = NULL
    ) +
    theme_void(base_size = 12)

  ggsave("outputs/plots/pie_chart.png", p_pie, width = 8, height = 8, dpi = 150)
  message("Gráfico de pie: outputs/plots/pie_chart.png")
}

# 4) Caja y bigotes
if (!is.null(num_col)) {
  if (!is.null(cat_col)) {
    box_df <- df |>
      filter(!is.na(.data[[cat_col]]), !is.na(.data[[num_col]])) |>
      mutate(cat_tmp = fct_lump_n(as.factor(.data[[cat_col]]), n = 8))

    p_box <- ggplot(box_df, aes(x = cat_tmp, y = .data[[num_col]])) +
      geom_boxplot(fill = "#74A9CF", outlier.alpha = 0.4) +
      coord_flip() +
      labs(
        title = sprintf("Caja y bigotes de %s por categoría", num_col),
        x = cat_col,
        y = num_col
      ) +
      theme_minimal(base_size = 12)
  } else {
    box_df <- df |> filter(!is.na(.data[[num_col]]))

    p_box <- ggplot(box_df, aes(x = "global", y = .data[[num_col]])) +
      geom_boxplot(fill = "#74A9CF", outlier.alpha = 0.4) +
      labs(
        title = sprintf("Caja y bigotes de %s", num_col),
        x = NULL,
        y = num_col
      ) +
      theme_minimal(base_size = 12)
  }

  ggsave("outputs/plots/boxplot.png", p_box, width = 10, height = 6, dpi = 150)
  message("Gráfico de caja y bigotes: outputs/plots/boxplot.png")
}

message("Análisis y visualizaciones completadas.")
