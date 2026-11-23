.DEFAULT_GOAL := all
.DELETE_ON_ERROR:

RSCRIPT ?= Rscript
IMAGE ?= coffee-quality-final:1.0
RAW := df_arabica_clean.csv
CORE := scripts/common.R
FIGURES := figures/01_origins.png figures/02_altitude_processing.png figures/03_adjusted_associations.png figures/04_relative_sensory_pca.png
TABLES := results/data_audit.csv results/column_audit.csv data/coffee_clean.csv results/origin_summary.csv results/variety_profiles.csv results/model_coefficients.csv results/model_sensitivity.csv results/model_diagnostics.csv results/pca_loadings.csv

.PHONY: all artifacts check clean docker-build docker-report help
all: report.html report.md
artifacts: $(FIGURES) $(TABLES)

data/coffee.rds: $(RAW) scripts/clean_data.R $(CORE)
	"$(RSCRIPT)" --vanilla scripts/clean_data.R $@

results/descriptive.rds: data/coffee.rds scripts/summarize.R $(CORE)
	"$(RSCRIPT)" --vanilla scripts/summarize.R $@

results/model.rds: data/coffee.rds scripts/model.R $(CORE)
	"$(RSCRIPT)" --vanilla scripts/model.R $@

results/pca.rds: data/coffee.rds scripts/pca.R $(CORE)
	"$(RSCRIPT)" --vanilla scripts/pca.R $@

figures/01_origins.png: data/coffee.rds results/descriptive.rds scripts/plot.R $(CORE)
	"$(RSCRIPT)" --vanilla scripts/plot.R 1 $@

figures/02_altitude_processing.png: data/coffee.rds results/descriptive.rds scripts/plot.R $(CORE)
	"$(RSCRIPT)" --vanilla scripts/plot.R 2 $@

figures/03_adjusted_associations.png: data/coffee.rds results/descriptive.rds results/model.rds scripts/plot.R $(CORE)
	"$(RSCRIPT)" --vanilla scripts/plot.R 3 $@

figures/04_relative_sensory_pca.png: data/coffee.rds results/descriptive.rds results/pca.rds scripts/plot.R $(CORE)
	"$(RSCRIPT)" --vanilla scripts/plot.R 4 $@

results/data_audit.csv: data/coffee.rds scripts/export_table.R $(CORE)
	"$(RSCRIPT)" --vanilla scripts/export_table.R audit $@
results/column_audit.csv: data/coffee.rds scripts/export_table.R $(CORE)
	"$(RSCRIPT)" --vanilla scripts/export_table.R columns $@
data/coffee_clean.csv: data/coffee.rds scripts/export_table.R $(CORE)
	"$(RSCRIPT)" --vanilla scripts/export_table.R cleaned $@
results/origin_summary.csv: results/descriptive.rds scripts/export_table.R $(CORE)
	"$(RSCRIPT)" --vanilla scripts/export_table.R country $@
results/variety_profiles.csv: results/descriptive.rds scripts/export_table.R $(CORE)
	"$(RSCRIPT)" --vanilla scripts/export_table.R profile $@
results/model_coefficients.csv: results/model.rds scripts/export_table.R $(CORE)
	"$(RSCRIPT)" --vanilla scripts/export_table.R coefficients $@
results/model_sensitivity.csv: results/model.rds scripts/export_table.R $(CORE)
	"$(RSCRIPT)" --vanilla scripts/export_table.R sensitivity $@
results/model_diagnostics.csv: results/model.rds scripts/export_table.R $(CORE)
	"$(RSCRIPT)" --vanilla scripts/export_table.R diagnostics $@
results/pca_loadings.csv: results/pca.rds scripts/export_table.R $(CORE)
	"$(RSCRIPT)" --vanilla scripts/export_table.R loadings $@

results/session_info.txt: scripts/session_info.R $(CORE)
	"$(RSCRIPT)" --vanilla scripts/session_info.R $@

report.md: report.Rmd $(FIGURES) $(TABLES) results/descriptive.rds results/model.rds results/pca.rds results/session_info.txt scripts/render_report.R
	"$(RSCRIPT)" --vanilla scripts/render_report.R markdown

report.html: report.md report.css scripts/render_report.R
	"$(RSCRIPT)" --vanilla scripts/render_report.R html

check: all
	"$(RSCRIPT)" --vanilla scripts/check.R

docker-build:
	docker build -t $(IMAGE) .

docker-report:
	docker run --rm --network none -v "$(CURDIR):/project" -w /project $(IMAGE) make -B all check

# Remove only generated files. The original CSV, source code, and Git history stay intact.
clean:
	rm -f data/coffee.rds data/coffee_clean.csv results/descriptive.rds results/model.rds results/pca.rds $(TABLES) $(FIGURES) results/session_info.txt report.md report.html

help:
	@printf '%s\n' 'make              Build report.html and report.md' 'make artifacts    Build figures and intermediate tables' 'make check        Build and validate results' 'make clean        Remove generated outputs only' 'make docker-build Build the container image' 'make docker-report Rebuild and check inside Docker without network access'
