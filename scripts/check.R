source("scripts/common.R")
require_packages("digest")
stopifnot(identical(digest::digest(file = raw_file, algo = "sha256"), raw_sha256))
raw <- read.csv(raw_file, check.names = FALSE)
obj <- readRDS("data/coffee.rds")
d <- obj$data
m <- readRDS("results/model.rds")
p <- readRDS("results/pca.rds")
stopifnot(nrow(d) == nrow(raw), identical(d$sample_id, raw$ID),
          all(d$total_points == raw[["Total Cup Points"]]),
          nrow(d) == 207L, sum(d$model_eligible) == 172L,
          !anyDuplicated(d$sample_id), all(!is.na(d$total_points)),
          sum(d$altitude_flag == "unit_unverified") == 4L,
          all(is.na(d$altitude[d$altitude_flag != "usable"])),
          all(is.na(d$moisture[d$moisture_flag != "usable"])),
          all(nchar(d$model_exclusion_reason[!d$model_eligible]) > 0L),
          all(nchar(d$model_exclusion_reason[d$model_eligible]) == 0L))
sensory_all <- c(sensory_names, "Uniformity", "Clean Cup", "Sweetness", "Overall")
score_delta <- raw[["Total Cup Points"]] - (rowSums(raw[, sensory_all]) - raw$Defects)
stopifnot(max(abs(score_delta)) < .021)
X <- model.matrix(m$fit)
stopifnot(m$fit$rank == ncol(X), nobs(m$fit) == 172L,
          all(is.finite(as.matrix(m$coefficients[, c("estimate", "std_error", "lower", "upper")]))),
          all(m$coefficients$lower <= m$coefficients$estimate),
          all(m$coefficients$upper >= m$coefficients$estimate),
          !any(sensory_names %in% all.vars(formula(m$fit))[-1]))
stopifnot(nrow(p$scores) == 207L, abs(sum(p$variance)-1) < 1e-12,
          max(abs(rowSums(p$relative_profiles))) < 1e-12,
          sum(p$variance > 1e-10) == 5L,
          max(abs(p$pca$x %*% t(p$pca$rotation) +
                    matrix(p$pca$center, nrow(d), length(sensory_names), byrow = TRUE) -
                    p$relative_profiles)) < 1e-10)
csv_coef <- read.csv("results/model_coefficients.csv", check.names = FALSE)
stopifnot(isTRUE(all.equal(csv_coef$estimate, m$coefficients$estimate, tolerance = 1e-12)))
figures <- c("01_origins.png", "02_altitude_processing.png", "03_adjusted_associations.png", "04_relative_sensory_pca.png")
for (file in file.path("figures", figures)) {
  signature <- readBin(file, what = "raw", n = 8)
  stopifnot(identical(signature, as.raw(c(137,80,78,71,13,10,26,10))), file.info(file)$size > 10000)
}
md <- paste(readLines("report.md", warn = FALSE), collapse = "\n")
html <- paste(readLines("report.html", warn = FALSE), collapse = "\n")
stopifnot(!grepl("`r ", md, fixed = TRUE), !grepl("NaN|Inf points", md),
          !grepl("plot of chunk", md, fixed = TRUE),
          all(vapply(figures, function(x) grepl(x, md, fixed = TRUE), logical(1))))
images <- gregexpr("data:image/png;base64,", html, fixed = TRUE)[[1]]
stopifnot(sum(images > 0) == 4L)
cat("Checks passed: immutable source; cohort and cleaning flags; no sensory-to-total leakage;\n",
    "full-rank model; PCA reconstruction; exported coefficients; four figures embedded in HTML.\n", sep = "")
