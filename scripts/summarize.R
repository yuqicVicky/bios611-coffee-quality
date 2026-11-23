source("scripts/common.R")
out <- commandArgs(trailingOnly = TRUE)[1]
obj <- readRDS("data/coffee.rds")
d <- obj$data
group_summary <- function(group) {
  pieces <- split(d$total_points, group, drop = TRUE)
  z <- do.call(rbind, lapply(names(pieces), function(g) {
    x <- pieces[[g]]
    data.frame(group = g, n = length(x), mean = mean(x), sd = sd(x),
               median = median(x), q25 = unname(quantile(x, .25)), q75 = unname(quantile(x, .75)))
  }))
  z[order(-z$n, z$group), ]
}
country <- group_summary(d$country)
method <- group_summary(d$processing)
variety <- group_summary(d$variety_group)
sensory <- as.matrix(d[, sensory_names])
relative <- sensory - rowMeans(sensory)
profile <- do.call(rbind, lapply(obj$common_varieties, function(v) {
  data.frame(variety = v, n = sum(d$variety == v, na.rm = TRUE),
             as.list(colMeans(relative[which(d$variety == v), , drop = FALSE])), check.names = FALSE)
}))
save_result(list(country = country, method = method, variety = variety, profile = profile,
                 overall = c(n = nrow(d), mean = mean(d$total_points), sd = sd(d$total_points),
                             min = min(d$total_points), max = max(d$total_points)),
                 altitude_plot_n = sum(!is.na(d$altitude) & !is.na(d$processing))), out)
