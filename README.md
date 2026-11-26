# Coffee quality: origin, production and sensory profiles

BIOS 611 final project using the **Coffee Quality Data (CQI May-2023)** snapshot supplied for the submitted proposal: 207 samples from 22 origins.

After building, open **[report.html](report.html)** for the self-contained report, **[presentation.html](presentation.html)** for the offline presentation, and **[presentation_notes.html](presentation_notes.html)** for the English speaking script and Chinese preparation guide. The Markdown report is **[report.md](report.md)**. The analysis uses four figures to examine origin differences, altitude within processing methods, adjusted regression associations, and relative sensory profiles through PCA.

## Build with Docker

Run these commands from the repository root:

```sh
docker build -t coffee-quality-final:1.1 .
docker run --rm --network none -v "$PWD:/project" -w /project coffee-quality-final:1.1 make -B all check
```

The first command needs internet access to obtain the Rocker image. The Dockerfile pins the multi-architecture `rocker/tidyverse:4.5.3` image by SHA-256 digest, fixing its bundled R and package environment. After that, analysis and report construction run without network access. The bind mount writes the report and generated artifacts into this repository. `-B` forces a fresh computation rather than reusing outputs from a different environment. On Linux, add `--user "$(id -u):$(id -g)" -e HOME=/tmp` to `docker run` if files should be owned by your host user.

The image also contains the project source and can run without a bind mount:

```sh
docker run --rm --network none coffee-quality-final:1.1
```

This independently builds and checks the report inside the container; the temporary outputs disappear when that container exits. Use the bind-mount command when you want to retain them.

## Build locally

Requirements: R, GNU Make, Pandoc, and R packages `ggplot2`, `knitr`, `rmarkdown`, `digest`, and `jsonlite`. The Docker environment is the reproducible reference; local package versions may differ.

```sh
make -j2
make check
```

For initial local setup only, if needed:

```r
install.packages(c("ggplot2", "knitr", "rmarkdown", "digest", "jsonlite"), repos = "https://cloud.r-project.org")
```

If Pandoc is not on PATH, set `RSTUDIO_PANDOC` to its directory. The build script also detects the standard macOS RStudio bundled location.

| Command | Result |
|:--|:--|
| `make` | Report, offline presentation, speaker guide and all required artifacts |
| `make report` | Final HTML and Markdown report |
| `make presentation` | 12 main slides + 2 backup slides, speaker guide and presentation data |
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
presentation.Rmd + the same analysis objects and four figures
    -> presentation.md -> presentation.html
presentation_notes.Rmd + model and PCA objects
    -> presentation_notes.md -> presentation_notes.html
scripts/presentation_data.R
    -> results/presentation.json (editable slide companion data)
```

Git tracks source files, the original CSV, and build instructions. All generated reports, slides, tables, figures and RDS intermediates are ignored and rebuilt as needed, following the course guidance on fresh-checkout builds. The generated HTML files are convenient standalone deliverables after running `make`. `results/session_info.txt` records the environment used for the latest build. Running `make clean` before `make` also rebuilds this environment record.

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

## Presentation and speaker guide

The offline presentation has 12 main slides and 2 backup slides, with a suggested 8–10 minute speaking plan. This is a preparation choice, not an instructor-specified time limit. Use arrow keys in `presentation.html`, its overview button, or browser printing. `presentation_notes.html` contains an English script, a five-minute compression plan, Chinese explanations and 14 possible questions with answers.

An editable Spaces companion is available at [Coffee Quality: Origin, Production and Sensory Profiles](page://page_3da4fd93d15c8191941b11371d28e96b). The native document's verified Page ID is `page_3da4fd93d15c8191941b11371d28e96b`; access depends on the owner's account. Its charts and tables summarize the same computed results. The offline HTML deck displays all four full report figures. The companion's layout code is in `scripts/spaces_deck.mjs`, and its numeric inputs are rebuilt as `results/presentation.json`. The cloud editing session is not required to build any local deliverable.

## Course requirements and submission

The [course rubric](https://gitlab.com/vincent-toups/outer-planets/-/blob/main/project/rubric.md) requests a data description, 4–6 figures tied to research questions, 1–2 course methods, concluding notes and future directions. The instructor's subsequent notice supplied with this assignment says approximately four interesting figures and explanatory text. This project provides four figures, multiple linear regression and PCA, and a dedicated future-directions section.

| Requirement | Project implementation |
|:--|:--|
| Git repository and .gitignore | Source history and exclusion of generated artifacts |
| README and data access | This document; original CSV and Kaggle provenance |
| Docker environment | Pinned Rocker image and dependency checks |
| Makefile with clean and dependencies | Individually rebuildable cleaning, models, figures, tables and documents |
| Data description | Report introduction, variable-group table, missingness and cleaning audits |
| Around four figures | Origin distributions, altitude panels, adjusted associations, sensory PCA |
| Course methods | Multiple linear regression and principal component analysis |
| Conclusions and future directions | Dedicated sections in the report and presentation |
| Presentation preparation | 12 main slides, 2 backups, English script and Chinese Q&A guide |

The published schedule lists presentations on November 30 and December 2, 2026, with the final project due December 3. The public repository does not specify individual presentation timing, slide count, submission platform or a separate presentation rubric. Follow any later instructor announcement for those details.

Submit the source repository and the generated `report.html` as directed by the instructor. Include `presentation.html` and the speaker guide for your own use; whether slides must be uploaded separately is not stated. Git hosting and submission to the instructor are separate from preparing a local repository. Do not assume this repository is already published remotely.

For an independent test, clone the repository into a new directory, then follow the Docker commands above. A local source repository can also be cloned by path. Build outputs are generated after cloning and do not need to be pre-populated.

The prepared delivery archive includes a `coffee-quality-final.bundle` file containing the local Git history. To recover a source repository from it, run:

```sh
git clone -b codex/coffee-final-presentation coffee-quality-final.bundle coffee-quality-source
cd coffee-quality-source
```

The archive also includes generated HTML outputs for immediate viewing. The restored Git repository contains source files; rebuild the outputs with the Docker commands above. The bundle is a portable Git repository backup, not an online repository URL.

## Validation

`make all check` validates the immutable source checksum, analysis cohorts, model rank, absence of sensory-to-total leakage, PCA reconstruction, exported results, four embedded report figures, 14 local presentation slides and consistency of presentation data. `make -q all` should succeed without rebuilding after an unchanged successful build.

The Docker build excludes generated data and documents from its context. Run its default command with `--network none` to test that source files and installed dependencies are sufficient. Test logs and temporary render checks belong in the ignored `validation/` directory.

Verified on November 26, 2026: a fresh local clone with no generated outputs built successfully inside Docker with execution networking disabled; `make clean`, `make -j2 all check` and the unchanged `make -q all` check passed. Local and Docker regression coefficients and PCA loadings agreed to numerical precision. An independent comparison with `sandwich::vcovHC(type = "HC3")` gave a maximum standard-error difference below `4e-13`. An offline browser check found all 14 slide pages and all four report figures intact, with no page errors or slide overflow; the report, slides and speaker guide were also inspected visually.
