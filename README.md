# AI Risk Classification Across Federal Agencies

**A multilevel analysis of the 2024 Federal AI Use Case Inventory**

Grace Flandreau · M.S. Data Analytics and Policy, Johns Hopkins University · Final project for Advanced Quantitative Methods

## Overview

Under OMB Memorandum M-24-10, each federal agency had to decide whether its AI use cases were *rights-impacting*, *safety-impacting*, both, or neither. Classifying a use case as impacting triggered minimum risk-management practices, but agencies made that classification themselves. This project asks:

> **How much of the variation in AI risk classification is attributable to the reporting agency, and how much remains after accounting for what the AI is used for (topic area), its stage of development, and whether it is an off-the-shelf commercial product?**

Use cases are nested within agencies, so the analysis uses multilevel logistic regression (random intercept for agency), fit with `lme4::glmer()`.

## Key findings

- About **64%** of the latent variation in classification lies between agencies (empty-model ICC = 0.64; median odds ratio ≈ 9.9).
- Topic, stage of development, and commercial AI status explain roughly **half** of that agency variance (agency variance 5.78 → 2.74). Substantial variation remains (ICC = 0.45; median odds ratio ≈ 4.9).
- Within the same agency, health (OR ≈ 20.8) and law & justice (OR ≈ 17.8) use cases are far more likely to be classified as impacting than mission-enabling ones; pilot and pre-deployment use cases are about 70% less likely than operational ones.
- Agencies' disclosure completeness does not explain the differences.
- Sensitivity analyses show that variation also exists *within* agencies (across bureaus and topic areas), and that results hold when unassessed use cases are coded as not impacting.

## Data

- **Source:** U.S. Office of Management and Budget, [2024 Federal AI Use Case Inventory](https://github.com/ombegov/2024-Federal-AI-Use-Case-Inventory). Archived on DataLumos (ICPSR), DOI [10.3886/E220361V2](https://doi.org/10.3886/E220361V2).
- **File used:** `data/2024_consolidated_ai_inventory_raw_v2.csv` (2,133 use cases, 41 agencies), which matches OMB's published totals. The repository's earlier file contains only 1,757 use cases.
- The data are public. `R/00_get_data.R` downloads the CSV and its data dictionary into `data/raw/`, and a copy is included in this repository.
- **Analytic sample:** 2,057 use cases in 337 bureaus in 40 agencies, after excluding 60 use cases with no classification, 4 with no reported stage, and 12 with missing commercial AI status.

## Repository structure

```
├── R/
│   └── 00_get_data.R        # downloads the raw inventory and data dictionary
├── analysis/
│   ├── 01_clean.qmd         # recodes outcome, clustering IDs, and predictors
│   ├── 02_eda.qmd           # nesting structure, agency rates, predictor patterns
│   └── 03_models.qmd        # M0–M2, diagnostics, sensitivity analyses
├── report/
│   └── report.qmd           # final written report (renders to HTML)
├── data/
│   ├── raw/                 # inventory CSV and data_dictionary.yaml
│   └── clean/               # cleaned and modeling datasets (.rds)
├── outputs/
│   ├── figs/                # saved figures
│   └── *.rds                # fitted models used by the report
├── _quarto.yml              # render order for the notebooks and report
├── renv.lock                # package versions
└── AQM Final Projects.Rproj
```

## How to reproduce

**Requirements:** R (4.4 or later), [Quarto](https://quarto.org/docs/get-started/), and RStudio (recommended).

1. Clone the repository and open `AQM Final Projects.Rproj` in RStudio.
2. Restore the package versions:
   ```r
   install.packages("renv")
   renv::restore()
   ```
3. Download the raw data (skip this if `data/raw/` already contains the files):
   ```r
   source("R/00_get_data.R")
   ```
4. Render the notebooks and report, in order, from the RStudio Terminal:
   ```bash
   quarto render
   ```
   This runs `01_clean.qmd` → `02_eda.qmd` → `03_models.qmd` → `report.qmd`. The cleaning notebook saves the datasets to `data/clean/`, the models notebook saves fitted models to `outputs/`, and the report reads those saved files rather than refitting the models.

The rendered report is `report/report.html`, a self-contained HTML file.

## Methods summary

| Model | Fixed effects | Purpose |
|---|---|---|
| M0 | intercept only | How much variation lies between agencies? |
| M1 (final) | topic, stage of development, commercial AI product | How much reflects what agencies use AI for? |
| M2 | M1 + agency disclosure completeness | Do reporting practices explain the rest? |

All models: binomial family, logit link, random intercept for agency, `bobyqa` optimizer, same 2,057 use cases. Reference categories are mission-enabling (topic), operational (stage), and non-commercial AI. Three topic areas with no impacting use cases were merged into "other" to avoid separation.

Diagnostics and sensitivity checks: convergence checks across five optimizers (`allFit()`), simulated residuals (DHARMa), recoding the unassessed use cases as not impacting, and three-level models adding bureau or agency × topic groups.

## Limitations

- The outcome is each agency's own classification, not an independent risk assessment.
- The inventory excludes the Department of Defense, the intelligence community, and most research uses.
- With 40 agencies, power for agency-level predictors is limited.
- Optional fields such as personally identifiable information were about half missing (all blank for DOJ) and could not be used as predictors.
- Estimates are associations, not causal effects.

OMB Memorandum M-25-21 (April 2025) has since replaced the rights- and safety-impacting categories with a single "high-impact" category, so future inventories will not be directly comparable to 2024.

## References

- Merlo, J., et al. (2006). A brief conceptual tutorial of multilevel analysis in social epidemiology: Using measures of clustering in multilevel logistic regression to investigate contextual phenomena. *Journal of Epidemiology and Community Health*, 60(4), 290–297.
- U.S. Office of Management and Budget. (2024). *Advancing Governance, Innovation, and Risk Management for Agency Use of Artificial Intelligence* (M-24-10).
- U.S. Office of Management and Budget. (2025). *Accelerating Federal Use of AI through Innovation, Governance, and Public Trust* (M-25-21).
