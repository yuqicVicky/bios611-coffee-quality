source("scripts/common.R")
mode <- commandArgs(trailingOnly = TRUE)[1]
if (identical(mode, "markdown")) {
  require_packages("knitr")
  knitr::knit("report.Rmd", output = "report.md", quiet = TRUE, envir = new.env(parent = globalenv()))
} else if (identical(mode, "html")) {
  require_packages("rmarkdown")
  # RStudio's bundled Pandoc is a local convenience; the container has Pandoc.
  if (!rmarkdown::pandoc_available()) {
    candidates <- Sys.glob("/Applications/RStudio.app/Contents/Resources/app/quarto/bin/tools/*/pandoc")
    if (length(candidates)) {
      Sys.setenv(RSTUDIO_PANDOC = dirname(candidates[1]))
      rmarkdown::find_pandoc(cache = FALSE)
    }
  }
  if (!rmarkdown::pandoc_available()) stop("Pandoc is unavailable. Use the Docker workflow.")
  rmarkdown::pandoc_convert("report.md", from = "markdown", to = "html5", output = "report.html",
                           options = c("--standalone", "--self-contained", "--toc", "--toc-depth=2", "--css=report.css"))
} else stop("Mode must be markdown or html.")
