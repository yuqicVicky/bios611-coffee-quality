source("scripts/common.R")
out <- commandArgs(trailingOnly = TRUE)[1]
d <- readRDS("data/coffee.rds")$data
X <- as.matrix(d[, sensory_names])
stopifnot(!anyNA(X))
relative <- X - rowMeans(X)
# All six traits use the same point scale. Row centering removes general level;
# column centering then describes deviations from the average sensory profile.
pca <- prcomp(relative, center = TRUE, scale. = FALSE)
# Fix arbitrary eigenvector signs for stable tables/plots across platforms.
for (j in seq_len(ncol(pca$rotation))) {
  anchor <- which.max(abs(pca$rotation[, j]))
  if (pca$rotation[anchor, j] < 0) {
    pca$rotation[, j] <- -pca$rotation[, j]
    pca$x[, j] <- -pca$x[, j]
  }
}
variance <- pca$sdev^2 / sum(pca$sdev^2)
scores <- data.frame(sample_id = d$sample_id, variety_group = d$variety_group,
                     country = d$country, PC1 = pca$x[, 1], PC2 = pca$x[, 2])
loadings <- data.frame(trait = rownames(pca$rotation), pca$rotation, row.names = NULL)
save_result(list(pca = pca, scores = scores, loadings = loadings,
                 variance = variance, relative_profiles = relative), out)
