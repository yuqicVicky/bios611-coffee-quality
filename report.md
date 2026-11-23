---
title: "Coffee origin, production and sensory quality"
subtitle: "An exploratory analysis of the CQI May-2023 dataset"
author: "BIOS 611 Final Project"
lang: en
---



## Research questions and data

This project asks which recorded production characteristics are associated with higher evaluated coffee quality, and whether varieties differ in their sensory profiles beyond an overall scoring level. I use the [Coffee Quality Data (CQI May-2023) dataset published by fatihb on Kaggle](https://www.kaggle.com/datasets/fatihb/coffee-quality-data-cqi). The supplied CSV contains **207 samples from 22 origins**, with 41 columns including two identical index columns. Total Cup Points ranges from 78.00 to 89.33, with a mean of 83.71 and standard deviation of 1.73.

The analysis combines data cleaning, grouped visualization, multiple linear regression and principal component analysis (PCA). It concerns associations among these evaluated samples. The file does not provide a probability-sampling design, so the results should not be interpreted as national coffee-quality rankings or causal effects of changing a production method.

> Higher reported altitude and fewer Category Two Defects are associated with higher total scores in the adjusted model. Processing-method contrasts remain uncertain. Relative sensory profiles show variation, but not a clean separation of varieties.

## Data preparation

The original CSV is retained unchanged and verified by its SHA-256 checksum before every data build. The cleaned table retains all 207 records, original strings and record-level flags. There are no fully duplicated records after removing the two index columns. Records are excluded only from analyses requiring unavailable or unresolved information.

| Field | Finding | Analysis decision |
|:--|:--|:--|
| Altitude | 50 ranges, one blank and four records above 3,000 reported units | Parse ranges to midpoints. Flag the four high records as unit-unverified and leave their analysis altitude unavailable. |
| Variety | Six blanks and 13 entries spelled `unknown` or `unknow` | Treat all 19 as unavailable for regression; retain their sensory observations for PCA. |
| Processing method | Five blanks and seven samples outside the three common methods | Restrict processing comparisons and the main model to washed, natural and honey. |
| Moisture percentage | One recorded zero | Flag as an unresolved zero/possible placeholder and exclude it from moisture-adjusted models. |
| Bag weight | Two entries of 19,200 kg | Flag as possible lot weights; bag weight is not a model predictor. |
| Constant fields | `Status`, `Clean Cup`, `Sweetness` and `Defects` do not vary | Exclude these from explanatory modeling. `Defects` is distinct from the varying Category One and Category Two fields. |

Altitude units are not explicitly given in the CSV. The working analysis assumes the retained ordinary values are comparable, but reports effects per **500 reported units**, not as a verified effect per 500 meters. The threshold is a conservative screening rule, not evidence that values above it are erroneous. No automatic feet-to-meters conversion is applied. A model without altitude is included as a sensitivity analysis.

For regression, origins and known variety labels represented by at least ten samples in the full data receive separate levels. Remaining origins and known varieties are pooled separately. The latter includes mixed-variety labels and is heterogeneous. These frequency rules do not use the outcome. Taiwan, Caturra and washed processing are the reference groups. After all eligibility rules, **172 of 207 samples** enter the primary model. Reasons for exclusion are recorded in `data/coffee_clean.csv`; several reasons can apply to one sample.

## 1. Quality across origins

<img src="figures/01_origins.png" alt="Total coffee scores by origin, with individual samples and boxplots." width="100%">

**Figure 1.** Total scores for origins represented by at least five samples. Boxes show the median and interquartile range; whiskers extend to observations within 1.5 interquartile ranges. All observations are also plotted as jittered dots. This display includes 180 samples; 27 from smaller origin groups are omitted from this figure only.

Ethiopia has a median of 85.25 among its 11 samples, compared with 81.79 among ten Brazilian samples. Taiwan contributes 61 observations, nearly three tenths of the dataset, and has a median of 84.58. These differences coexist with substantial within-origin variation and overlapping distributions. The composition of varieties, processing methods, farms and submitted lots can differ by origin, so a raw comparison does not isolate geography.

## 2. Altitude within processing methods

<img src="figures/02_altitude_processing.png" alt="Altitude and total score shown separately for washed, natural and honey processing." width="100%">

**Figure 2.** Altitude and total score for 191 samples with usable altitude and a common processing method. Each line is a separate unadjusted linear fit, and its band is a model-based 95% confidence interval for the mean score. Range-valued altitudes are represented by their midpoints; this ignores within-range uncertainty.

All three fitted lines slope upward, but observations remain widely scattered. The smaller natural and honey groups have less precise fitted trends. These panels do not establish that slopes differ between methods: an altitude-by-processing interaction is not tested here. They motivate examining altitude jointly with origin, variety and defects rather than relying only on an unadjusted scatterplot.

## 3. Adjusted associations with total quality

The primary linear model uses Total Cup Points as its outcome and includes altitude divided by 500, moisture percentage, `log(1 + Category Two Defects)`, processing method, variety group and origin group. It has 19 estimated coefficients, including the intercept, in 172 observations. Category Two Defects is the selected physical-defect measure; Category One Defects and Quakers are retained in the cleaned data but are not additional main-model terms. The log transformation reduces the influence of the high-count tail and permits zero defects.

**Sensory component scores are not predictors of total score.** Their sum already reproduces the total to rounding precision, so including them would answer an arithmetic question rather than the proposed production-characteristics question. Confidence intervals use HC3 heteroscedasticity-consistent standard errors and a residual-degrees-of-freedom t critical value. They are pointwise, exploratory intervals, with no multiple-comparison adjustment. The HC3 calculation follows the [documented covariance-estimation approach](https://sandwich.r-forge.r-project.org/reference/vcovHC.html).

<img src="figures/03_adjusted_associations.png" alt="Adjusted regression coefficients with 95 percent HC3 confidence intervals." width="100%">

**Figure 3.** Adjusted differences in total score, with 95% HC3 intervals. All displayed coefficients come from one model that also includes origin. The full coefficient table, including origin terms, is provided in `results/model_coefficients.csv`. A coefficient for a categorical group compares that group with its stated reference at the same modeled values of the other characteristics.

The estimated altitude association is **0.95 points (95% interval 0.53 to 1.36) per 500 reported units**. Comparing two Category Two Defects with none gives an estimated difference of **-0.71 points (95% interval -1.09 to -0.32)**, holding the other modeled characteristics fixed. Gesha differs from Caturra by **1.08 points (95% interval 0.25 to 1.92)**. These are conditional associations within this dataset, not evidence that increasing altitude or changing variety would cause those changes in score.

Natural processing differs from washed by -0.11 points (95% interval -0.65 to 0.44), and honey differs by -0.15 points (95% interval -0.98 to 0.68). Both intervals include zero and allow differences in either direction; this does not establish equivalence. Moisture also has an interval spanning zero. Origin and variety are unevenly distributed, and some combinations are absent, so the additive model necessarily pools information across groups.

The adjusted R-squared is 0.50, and the residual standard deviation is 1.18 points. These describe in-sample fit; no out-of-sample prediction performance is claimed.

### Sensitivity and influence

Removing altitude from the model allows 176 observations and avoids the comparability assumption for that field. Separately, I refit the primary specification after omitting the observation with the largest Cook's distance (source ID 22). That record remains in the primary analysis. This is an influence check, not a reason to discard it.


|Comparison                     |              Primary| No altitude adjustment| Largest Cook's distance omitted|
|:------------------------------|--------------------:|----------------------:|-------------------------------:|
|Two Category 2 defects vs none | -0.71 [-1.09, -0.32]|   -0.71 [-1.12, -0.31]|            -0.76 [-1.13, -0.38]|
|Gesha vs Caturra               |    1.08 [0.25, 1.92]|      1.45 [0.57, 2.32]|               1.08 [0.24, 1.92]|
|Natural vs washed              |  -0.11 [-0.65, 0.44]|    -0.10 [-0.64, 0.45]|             -0.10 [-0.64, 0.44]|
|Honey vs washed                |  -0.15 [-0.98, 0.68]|    -0.21 [-1.11, 0.68]|             -0.36 [-1.13, 0.41]|

Entries are point estimates [95% intervals] in total-score points. The directions of the defect and Gesha associations persist in these checks, while processing comparisons remain uncertain. The no-altitude analysis changes both adjustment and, slightly, the analyzed sample; it cannot distinguish those two sources of change. Maximum leverage is 0.313, and 15 observations exceed the descriptive Cook's-distance screen of 4/n. HC3 adjusts the variance estimate for unequal residual variance and leverage but does not fix confounding or dependence between samples.

## 4. Sensory profiles beyond a general quality level

For this question, I use Aroma, Flavor, Aftertaste, Acidity, Body and Balance. Clean Cup and Sweetness are constant; Uniformity is 10 for 205 of 207 samples and is excluded. Overall is an overall judgment rather than a particular sensory attribute. All six selected traits are observed for every sample.

For each sample I subtract its mean across the six traits. A positive value then means a trait was scored above that sample's own average, not that it was absolutely high. PCA is applied to these relative profiles after column centering, without variance scaling, since all six traits share the same score units. This uses R's [singular-value-decomposition-based `prcomp`](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/prcomp.html). Row centering creates a zero-sum constraint, so there are at most five nonzero components; contrasts induced by this transformation are not evidence of biological trade-offs.

<img src="figures/04_relative_sensory_pca.png" alt="PCA of relative sensory profiles, with samples colored by variety and loadings for the first two axes." width="100%">

**Figure 4.** PCA scores for all 207 samples and loadings for the first two components. Colors indicate recorded variety groups, not clusters estimated from the data. PC1 and PC2 account for 38.5% and 20.5% of relative-profile variation, respectively (59.0% combined).

PC1 mainly contrasts relatively stronger Aroma with relatively stronger Body. PC2 places Aroma and Body against Aftertaste and Flavor. Varieties overlap substantially, so this projection does not establish distinct variety-specific sensory classes. As an illustrative descriptive comparison, the Gesha samples average 0.116 points above their own six-trait average for Aroma and -0.121 for Body. The corresponding Caturra values are 0.024 and 0.002. These small relative differences are descriptive, unadjusted for origin, and do not describe specific flavor notes such as fruit or chocolate, which are absent from the file.

## Interpretation and limitations

The strongest patterns in this analysis are the adjusted altitude and defect associations, together with a higher adjusted score for Gesha relative to Caturra. Processing method alone offers a less clear distinction. The sensory analysis adds a different perspective: differences in the balance of sensory scores coexist with substantial overlap among varieties.

Several limits qualify these findings. The sample is small and unevenly distributed across origins, with only evaluated coffees represented. The primary regression excludes 35 samples; complete-case selection may change the population being described. Altitude units and range midpoints remain imperfect measurements. Pooled categories combine diverse origins and varieties, and mixed-variety names are not genetically verified labels. Samples may share farms, producers or evaluation conditions: HC3 addresses unequal residual variance, not within-producer dependence. The model assumes additive linear associations and has not been externally validated. None of the comparisons should be interpreted as a causal intervention or a ranking of all coffee from an origin.

## Reproducibility

The repository contains the immutable raw CSV, R scripts, a Dockerfile, a Makefile and this report source. Run:

```sh
docker build -t coffee-quality-final:1.0 .
docker run --rm --network none -v "$PWD:/project" -w /project coffee-quality-final:1.0 make -B all check
```

`make` builds the report and required intermediate artifacts; subsequent runs rebuild only affected targets. The report's counts, coefficients and PCA percentages are read from the saved analysis objects at build time. Four PNG figures, cleaned data, audit tables, model coefficients, sensitivity results, diagnostics and PCA loadings are also available separately. `report.html` embeds its figures and can be read offline; `report.md` references the PNG files. Package and R versions are recorded in `results/session_info.txt`.

Data source: [fatihb, Coffee Quality Data (CQI May-2023), Kaggle](https://www.kaggle.com/datasets/fatihb/coffee-quality-data-cqi). The CSV was supplied locally on November 23, 2026. SHA-256: 589844ed89b5799989edda3f0aada9b8f5bf5fe75052bc2737eb0c56336f92c0.
