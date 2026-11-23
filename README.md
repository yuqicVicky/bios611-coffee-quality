# Coffee quality: origin, production and sensory profiles

BIOS 611 final project using the **Coffee Quality Data (CQI May-2023)** snapshot supplied for the submitted proposal: 207 samples from 22 origins.

Open **[report.html](report.html)** for the self-contained report, or **[report.md](report.md)** for the Markdown version. The analysis uses four figures to examine origin differences, altitude within processing methods, adjusted regression associations, and relative sensory profiles through PCA.

## Build with Docker

Run these commands from the repository root:

```sh
docker build -t coffee-quality-final:1.0 .
docker run --rm --network none -v "$PWD:/project" -w /project coffee-quality-final:1.0 make -B all check
```

The first command needs internet access to obtain the Rocker image. The Dockerfile pins the multi-architecture `rocker/tidyverse:4.5.3` image by SHA-256 digest, fixing its bundled R and package environment. After that, analysis and report construction run without network access. The bind mount writes the report and generated artifacts into this repository. `-B` forces a fresh computation rather than reusing outputs from a different environment. On Linux, add `--user "$(id -u):$(id -g)" -e HOME=/tmp` to `docker run` if files should be owned by your host user.

The image also contains the project source and can run without a bind mount:

```sh
docker run --rm --network none coffee-quality-final:1.0
```

This independently builds and checks the report inside the container; the temporary outputs disappear when that container exits. Use the bind-mount command when you want to retain them.

## Build locally

Requirements: R, GNU Make, Pandoc, and R packages `ggplot2`, `knitr`, `rmarkdown`, and `digest`. The Docker environment is the reproducible reference; local package versions may differ.

```sh
make -j2
make check
```

For initial local setup only, if needed:

```r
install.packages(c("ggplot2", "knitr", "rmarkdown", "digest"), repos = "https://cloud.r-project.org")
```

If Pandoc is not on PATH, set `RSTUDIO_PANDOC` to its directory. The build script also detects the standard macOS RStudio bundled location.

| Command | Result |
|:--|:--|
| `make` | Final HTML and Markdown reports, plus all required artifacts |
| `make artifacts` | Four figures and analysis tables |
| `make check` | Validate source integrity, cohort, model, PCA and report |
| `make figures/03_adjusted_associations.png` | Build only that figure and its prerequisites |
| `make clean` | Remove named generated files, preserving raw data and source |
| `make docker-build` | Build the Docker image |
| `make docker-report` | Force a full rebuild and checks inside Docker |

The Makefile describes actual file dependencies. Changing a model script rebuilds the model and its downstream figure, tables and report; changing only report text does not refit models. `make -j2` is supported. An unchanged second `make` does no work.

## Files and dependency flow

```text
df_arabica_clean.csv             Immutable source snapshot
scripts/clean_data.R             Explicit cleaning and eligibility flags
    -> data/coffee.rds           Clean data and audit metadata
    -> data/coffee_clean.csv     All samples, including flagged/excluded records
scripts/summarize.R              Group summaries and relative trait means
scripts/model.R                  Main regression, HC3 intervals, sensitivity fits
scripts/pca.R                    PCA of row-centered sensory profiles
    -> results/*.rds            Intermediate analysis objects
scripts/plot.R                  Four figure targets
    -> figures/*.png
scripts/export_table.R          Independently rebuildable CSV targets
    -> results/*.csv
report.Rmd + analysis objects + figures + tables
    -> report.md
report.md + report.css
    -> report.html
```

The CSV exports and final report/figures are included for convenient inspection. RDS intermediates are ignored by Git and rebuilt as needed. `results/session_info.txt` records the environment used for the latest build. Running `make clean` before `make` also rebuilds this environment record.

## Analysis choices

- Original raw values remain untouched. The cleaned CSV retains source IDs, original text, flags and per-record model-exclusion reasons.
- Altitude ranges become midpoints. One missing value and four values with unresolved units are unavailable in the primary analysis. No unverified feet-to-meters conversion is made. Effects are expressed per 500 **reported units**.
- Unknown/misspelled unknown varieties and one zero moisture reading are treated as unavailable in the relevant models. These decisions are not applied to unrelated sensory observations.
- Common processing comparisons use washed, natural and honey. Other processing labels are preserved but excluded from this comparison.
- Origins and known varieties with at least ten observations receive individual model levels; others are pooled. The origin figure uses a separate descriptive threshold of five samples.
- The main regression uses 172 complete cases and 19 coefficients. It includes altitude, moisture, Category Two Defects, processing, variety and origin. Sensory components are not used to predict their own total.
- HC3 intervals are pointwise exploratory intervals. Sensitivity analyses omit altitude or the largest-Cook's-distance observation. These are not causal effects or externally validated predictions.
- PCA uses all 207 samples and six sensory attributes, centered within each sample to distinguish profile shape from general scoring level. The first two axes represent about 59% of relative-profile variation.

See the report for findings, interpretation, missingness, unit assumptions, sparse categories and independence limitations.

## Data provenance and references

- [fatihb: Coffee Quality Data (CQI May-2023), Kaggle](https://www.kaggle.com/datasets/fatihb/coffee-quality-data-cqi). Downloaded and supplied locally on November 23, 2026. The source page's data terms apply; this project does not assign a new license to the source data.
- Raw filename: `df_arabica_clean.csv`.
- SHA-256: `589844ed89b5799989edda3f0aada9b8f5bf5fe75052bc2737eb0c56336f92c0`.
- [R documentation: `prcomp`](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/prcomp.html).
- [HC covariance estimation documentation](https://sandwich.r-forge.r-project.org/reference/vcovHC.html).
- [Rocker versioned images](https://rocker-project.org/images/versioned/rstudio.html).

## Submission

Submit the Git repository containing this README, `Dockerfile`, `Makefile`, the raw CSV, scripts, report source, and completed report/figures. The HTML report is readable without running code. The Docker and Make commands above reproduce the analysis from source. A remote hosting URL is separate from the local Git repository and should be added only when choosing the submission destination.

## Verification performed

Verified on November 23, 2026:

- A fresh Docker image contained source files only, with generated data, figures and reports excluded from the build context. It successfully ran `make -j2 all check` with networking disabled. An immediate `make -q all` confirmed that all outputs were up to date.
- The container used R 4.5.3 on Linux ARM64, ggplot2 4.0.3, knitr 1.51, rmarkdown 2.31 and digest 0.6.39. The full environment record accompanies the report.
- A local R 4.4.1 build and the Linux Docker build agreed on coefficients and HC3 intervals to within 1e-8, and on PCA variance/loadings to within 1e-10.
- The custom HC3 standard errors agreed with an independent `sandwich::vcovHC(type="HC3")` calculation (maximum discrepancy below 1e-9). PCA explained variance agreed with an independent covariance eigendecomposition.
- The source checksum, retained sample IDs, model exclusions, full-rank model, PCA reconstruction, CSV coefficients and four embedded report images passed `make check`.
- Figures were visually reviewed, and the generated HTML was inspected in a browser for loaded images, table layout and horizontal overflow.
