source("scripts/common.R")
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 2L) stop("Usage: export_table.R table_name output.csv")
table_name <- args[1]
z <- switch(table_name,
  audit = readRDS("data/coffee.rds")$audit,
  columns = readRDS("data/coffee.rds")$column_audit,
  cleaned = readRDS("data/coffee.rds")$data,
  country = readRDS("results/descriptive.rds")$country,
  profile = readRDS("results/descriptive.rds")$profile,
  coefficients = readRDS("results/model.rds")$coefficients,
  sensitivity = readRDS("results/model.rds")$sensitivity,
  diagnostics = readRDS("results/model.rds")$diagnostics,
  loadings = readRDS("results/pca.rds")$loadings,
  stop("Unknown table: ", table_name)
)
write_table(z, args[2])
