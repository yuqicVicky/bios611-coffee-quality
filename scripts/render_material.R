source("scripts/common.R")
require_packages(c("knitr", "rmarkdown"))
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 3L) stop("Usage: render_material.R source.Rmd output.md|output.html markdown|html")
input <- args[1]; output <- args[2]; mode <- args[3]
if (mode == "markdown") {
  knitr::knit(input, output = output, quiet = TRUE, envir = new.env(parent = globalenv()))
} else if (mode == "html") {
  if (!rmarkdown::pandoc_available()) {
    candidates <- Sys.glob("/Applications/RStudio.app/Contents/Resources/app/quarto/bin/tools/*/pandoc")
    if (length(candidates)) {
      Sys.setenv(RSTUDIO_PANDOC = dirname(candidates[1]))
      rmarkdown::find_pandoc(cache = FALSE)
    }
  }
  if (!rmarkdown::pandoc_available()) stop("Pandoc is unavailable. Use Docker.")
  slides <- identical(basename(output), "presentation.html")
  options <- c("--standalone", "--self-contained", "--section-divs",
               paste0("--css=", if (slides) "presentation.css" else "report.css"))
  if (slides) options <- c(options, "--include-after-body=scripts/slides.html")
  else options <- c(options, "--toc", "--toc-depth=2")
  rmarkdown::pandoc_convert(input, from = "markdown", to = "html5", output = output, options = options)
} else stop("Unknown rendering mode")
