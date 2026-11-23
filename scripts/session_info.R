source("scripts/common.R")
out <- commandArgs(trailingOnly = TRUE)[1]
require_packages(c("ggplot2", "knitr", "rmarkdown", "digest"))
dir.create(dirname(out), showWarnings = FALSE, recursive = TRUE)
writeLines(c(capture.output(sessionInfo()), "", "Direct package versions:",
             vapply(c("ggplot2", "knitr", "rmarkdown", "digest"),
                    function(x) paste(x, as.character(packageVersion(x))), character(1))), out)
