source("scripts/common.R")
out <- commandArgs(trailingOnly = TRUE)[1]
obj <- readRDS("data/coffee.rds")
d <- obj$data
d$processing <- factor(d$processing, levels = process_levels)
d$country_group <- factor(d$country_group, levels = c("Taiwan", setdiff(sort(unique(d$country_group)), "Taiwan")))
d$variety_group <- factor(d$variety_group, levels = c("Caturra", setdiff(sort(unique(na.omit(d$variety_group))), "Caturra")))
form <- total_points ~ altitude_500 + moisture + log_defects + processing + variety_group + country_group
fit <- lm(form, data = d[d$model_eligible, ], x = TRUE, y = TRUE)
if (fit$rank != ncol(fit$x)) stop("Main model is rank deficient; review category coding.")
hc3 <- function(fit, name) {
  X <- model.matrix(fit)
  if (fit$rank != ncol(X)) stop("Rank-deficient sensitivity model: ", name)
  h <- hatvalues(fit)
  if (any(h >= 1 - 1e-8)) stop("Leverage too high to estimate HC3 intervals.")
  bread <- solve(crossprod(X))
  meat <- crossprod(X, X * as.numeric((residuals(fit) / (1 - h))^2))
  V <- bread %*% meat %*% bread
  se <- sqrt(pmax(diag(V), 0))
  crit <- qt(.975, df.residual(fit))
  data.frame(model = name, term = names(coef(fit)), estimate = unname(coef(fit)),
             std_error = se, lower = coef(fit) - crit * se, upper = coef(fit) + crit * se,
             n = nobs(fit), row.names = NULL)
}
coefs <- hc3(fit, "Primary")
main <- d[d$model_eligible, ]
diag <- data.frame(sample_id = main$sample_id, fitted = fitted(fit), residual = residuals(fit),
                    leverage = hatvalues(fit), cooks_distance = cooks.distance(fit))
largest_cook <- diag$sample_id[which.max(diag$cooks_distance)]
without_alt <- lm(update(form, . ~ . - altitude_500), data = d, na.action = na.omit)
without_influence <- lm(form, data = main[main$sample_id != largest_cook, ])
sens <- rbind(coefs, hc3(without_alt, "No altitude adjustment"),
              hc3(without_influence, "Largest Cook's distance omitted"))
diag_summary <- data.frame(
  n = nobs(fit), parameters = fit$rank, residual_df = df.residual(fit),
  r_squared = summary(fit)$r.squared, adjusted_r_squared = summary(fit)$adj.r.squared,
  residual_sd = summary(fit)$sigma,
  max_leverage = max(diag$leverage), max_cooks_distance = max(diag$cooks_distance),
  largest_cook_sample_id = largest_cook,
  cooks_over_4_n = sum(diag$cooks_distance > 4 / nobs(fit))
)
save_result(list(fit = fit, coefficients = coefs, sensitivity = sens, diagnostics = diag,
                 diagnostic_summary = diag_summary,
                 counts = list(country = table(main$country_group), variety = table(main$variety_group),
                               processing = table(main$processing))), out)
