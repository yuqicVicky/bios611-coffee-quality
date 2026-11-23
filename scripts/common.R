options(stringsAsFactors = FALSE, width = 100)

raw_file <- "df_arabica_clean.csv"
raw_sha256 <- "589844ed89b5799989edda3f0aada9b8f5bf5fe75052bc2737eb0c56336f92c0"
sensory_names <- c("Aroma", "Flavor", "Aftertaste", "Acidity", "Body", "Balance")
process_levels <- c("Washed", "Natural", "Honey")
palette_process <- c(Washed = "#367C89", Natural = "#AF623C", Honey = "#C79A32")

save_result <- function(x, path) {
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  saveRDS(x, path, version = 3)
}

write_table <- function(x, path) {
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  write.csv(x, path, row.names = FALSE, na = "")
}

require_packages <- function(packages) {
  missing <- packages[!vapply(packages, requireNamespace, logical(1), quietly = TRUE)]
  if (length(missing)) stop("Missing R packages: ", paste(missing, collapse = ", "),
                            ". Use the Docker workflow in README.md.")
}

theme_coffee <- function() {
  ggplot2::theme_minimal(base_size = 12, base_family = "sans") +
    ggplot2::theme(
      plot.background = ggplot2::element_rect(fill = "#FFFDF9", colour = NA),
      panel.background = ggplot2::element_rect(fill = "#FFFDF9", colour = NA),
      panel.grid.minor = ggplot2::element_blank(),
      panel.grid.major = ggplot2::element_line(colour = "#E6E0D7", linewidth = 0.3),
      plot.title = ggplot2::element_text(face = "bold", size = 16, colour = "#322A25"),
      plot.subtitle = ggplot2::element_text(size = 11, colour = "#62594F", margin = ggplot2::margin(b = 12)),
      plot.caption = ggplot2::element_text(hjust = 0, colour = "#62594F", size = 10),
      axis.title = ggplot2::element_text(size = 11),
      strip.text = ggplot2::element_text(face = "bold", size = 11),
      legend.position = "bottom", legend.title = ggplot2::element_blank(),
      plot.margin = ggplot2::margin(14, 16, 12, 12)
    )
}

save_plot <- function(plot, path, width = 10.5, height = 6.5) {
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  grDevices::png(path, width = width, height = height, units = "in", res = 160,
                 type = "cairo", bg = "#FFFDF9")
  on.exit(grDevices::dev.off())
  print(plot)
}
