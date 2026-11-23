source("scripts/common.R")
require_packages("ggplot2")
library(ggplot2)
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 2L) stop("Usage: plot.R figure_number output.png")
which_figure <- as.integer(args[1]); out <- args[2]
d <- readRDS("data/coffee.rds")$data
s <- readRDS("results/descriptive.rds")

if (which_figure == 1L) {
  groups <- s$country[s$country$n >= 5, ]
  groups <- groups[order(groups$median, groups$group), ]
  labels <- paste0(groups$group, "  (n=", groups$n, ")")
  labels <- sub("Tanzania, United Republic Of", "Tanzania", labels, fixed = TRUE)
  labels <- sub("United States (Hawaii)", "Hawaii, United States", labels, fixed = TRUE)
  dat <- d[d$country %in% groups$group, ]
  dat$country_plot <- factor(dat$country, levels = groups$group, labels = labels)
  p <- ggplot(dat, aes(total_points, country_plot)) +
    geom_boxplot(width = .48, fill = "#DDEAE9", colour = "#426C71", outlier.shape = NA, linewidth = .45) +
    geom_point(position = position_jitter(width = 0, height = .12, seed = 611),
               alpha = .60, size = 1.7, colour = "#77533D") +
    labs(title = "Coffee quality differs within and across origins",
         subtitle = "Origins with at least five samples; ordered by median total score",
         x = "Total Cup Points", y = NULL,
         caption = sprintf("Each dot is one sample. %d of 207 samples shown; small groups and overlap matter.", nrow(dat))) +
    theme_coffee() + theme(panel.grid.major.y = element_blank())
  save_plot(p, out, height = 7)
} else if (which_figure == 2L) {
  dat <- d[!is.na(d$processing) & !is.na(d$altitude), ]
  counts <- table(factor(dat$processing, levels = process_levels))
  dat$processing <- factor(dat$processing, levels = process_levels)
  p <- ggplot(dat, aes(altitude, total_points, colour = processing)) +
    geom_point(alpha = .7, size = 2) +
    geom_smooth(method = "lm", formula = y ~ x, linewidth = .8, alpha = .15) +
    facet_wrap(~processing, nrow = 1, labeller = as_labeller(setNames(paste0(process_levels, " (n=", counts, ")"), process_levels))) +
    scale_colour_manual(values = palette_process) +
    labs(title = "Altitude and quality across processing methods",
         subtitle = "Descriptive straight-line fits with 95% confidence bands",
         x = "Reported altitude (range midpoint)", y = "Total Cup Points",
         caption = sprintf("n=%d. Four records with unverified altitude units and one missing altitude are excluded where applicable.\nThe fits do not adjust for origin or variety; only the three common processing methods are shown.", nrow(dat))) +
    theme_coffee() + theme(legend.position = "none")
  save_plot(p, out, width = 11, height = 5.7)
} else if (which_figure == 3L) {
  mod <- readRDS("results/model.rds")
  dat <- mod$coefficients
  dat <- dat[!grepl("^country_group|^\\(Intercept\\)$", dat$term), ]
  dat$group <- ifelse(grepl("^variety_group", dat$term), "Variety vs Caturra",
                       ifelse(grepl("^processing", dat$term), "Processing vs washed", "Continuous characteristics"))
  dat$label <- sub("^variety_group", "", dat$term)
  dat$label <- sub("^processing", "", dat$label)
  dat$label[dat$term == "altitude_500"] <- "Altitude: +500 reported units"
  dat$label[dat$term == "moisture"] <- "Moisture: +1 percentage point"
  dat$label[dat$term == "log_defects"] <- "Category 2 defects: +1 log(1 + count)"
  dat$group <- factor(dat$group, levels = c("Continuous characteristics", "Processing vs washed", "Variety vs Caturra"))
  dat$label <- factor(dat$label, levels = rev(unique(dat$label)))
  p <- ggplot(dat, aes(estimate, label)) +
    geom_vline(xintercept = 0, colour = "#9D958A", linetype = 2) +
    geom_segment(aes(x = lower, xend = upper, yend = label), colour = "#457D83", linewidth = .8) +
    geom_point(size = 2.7, colour = "#8B4D2D") +
    facet_grid(group ~ ., scales = "free_y", space = "free_y") +
    labs(title = "Associations after accounting for other recorded characteristics",
         subtitle = sprintf("Complete-case linear model, n=%d; pointwise 95%% HC3 robust intervals", nobs(mod$fit)),
         x = "Adjusted difference in Total Cup Points", y = NULL,
         caption = "Origin is included as an adjustment variable; its coefficients are in the accompanying table.\nThese are exploratory associations. The intervals are not corrected for multiple comparisons.") +
    theme_coffee() + theme(panel.grid.major.y = element_blank(), strip.text.y = element_text(angle = 0, size = 10))
  save_plot(p, out, width = 11, height = 7.7)
} else if (which_figure == 4L) {
  obj <- readRDS("results/pca.rds")
  dat <- obj$scores
  dat$variety_group[is.na(dat$variety_group)] <- "Unknown / missing"
  cols <- c(Bourbon = "#8A619A", Catimor = "#477BA3", Catuai = "#A28B37", Caturra = "#3F8F83",
             Gesha = "#B75942", Typica = "#C68843", "Other known varieties" = "#A2A5A2", "Unknown / missing" = "#CCCCCC")
  dat$variety_group <- factor(dat$variety_group, levels = names(cols))
  load <- rbind(data.frame(trait = obj$loadings$trait, component = "PC1", loading = obj$loadings$PC1),
                 data.frame(trait = obj$loadings$trait, component = "PC2", loading = obj$loadings$PC2))
  load$trait <- factor(load$trait, levels = rev(sensory_names))
  p1 <- ggplot(dat, aes(PC1, PC2, colour = variety_group)) +
    geom_hline(yintercept = 0, colour = "#DDD6CA", linewidth = .3) +
    geom_vline(xintercept = 0, colour = "#DDD6CA", linewidth = .3) +
    geom_point(size = 2.2, alpha = .75) + scale_colour_manual(values = cols, drop = FALSE) +
    labs(title = "A. Relative profiles overlap",
         x = sprintf("PC1 (%.1f%% of relative-profile variation)", 100 * obj$variance[1]),
         y = sprintf("PC2 (%.1f%%)", 100 * obj$variance[2])) +
    guides(colour = guide_legend(ncol = 2, override.aes = list(alpha = 1))) +
    theme_coffee() + theme(plot.title = element_text(size = 13, face = "bold"), legend.text = element_text(size = 9))
  p2 <- ggplot(load, aes(loading, trait, colour = component)) +
    geom_vline(xintercept = 0, colour = "#9D958A", linetype = 2) +
    geom_segment(aes(x = 0, xend = loading, yend = trait), linewidth = .8) +
    geom_point(size = 2.7) + facet_wrap(~component, ncol = 1) +
    scale_colour_manual(values = c(PC1 = "#367C89", PC2 = "#AF623C")) +
    labs(title = "B. Contrasts defining the axes", x = "PCA loading", y = NULL) +
    theme_coffee() + theme(plot.title = element_text(size = 13, face = "bold"), legend.position = "none")
  dir.create(dirname(out), recursive = TRUE, showWarnings = FALSE)
  png(out, width = 12, height = 7, units = "in", res = 160, type = "cairo", bg = "#FFFDF9")
  grid::grid.newpage()
  grid::grid.text("Sensory differences beyond a sample's overall scoring level", x = .04, y = .97,
                 just = "left", gp = grid::gpar(fontsize = 17, fontface = "bold", col = "#322A25"))
  print(p1, vp = grid::viewport(x = .30, y = .49, width = .59, height = .88))
  print(p2, vp = grid::viewport(x = .80, y = .49, width = .40, height = .88))
  grid::grid.text("All 207 samples; six sensory traits, centered within each sample before PCA. Colors describe variety, not inferred clusters.",
                 x = .04, y = .02, just = "left", gp = grid::gpar(fontsize = 10, col = "#62594F"))
  dev.off()
} else stop("Figure must be 1, 2, 3, or 4.")
