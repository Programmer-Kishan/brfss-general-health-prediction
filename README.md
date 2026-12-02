# Predicting Self-Reported General Health from Non-Invasive Survey Indicators

Group project for **STAT5003 Computational Statistical Methods** (University of Sydney, 2026),
W01 Group 05: Kishan Kathare, Vinayak Nair, Pranjal Desai, Khyati Jain.

We predict a respondent's self-rated general health (`GENHLTH`: Excellent, Very good, Good,
Fair, Poor) from non-invasive survey indicators in the **CDC Behavioral Risk Factor
Surveillance System (BRFSS) 2022** (443,934 respondents), and rank which predictors matter,
separating modifiable factors (sleep, activity, checkups, BMI) from fixed ones (age, sex, race).

## Results at a glance

Models were compared by **macro-F1** (each health tier counts equally, so the model cannot
win by predicting the majority class) using repeated stratified 5 x 3 cross-validation on an
80% training split, with a 20% hold-out test set (88,784 respondents).

| Model | CV macro-F1 | CV kappa |
|---|---|---|
| Multinomial logistic regression | **0.411** | 0.229 |
| Multinomial lasso | 0.411 | 0.229 |
| LDA | 0.409 | 0.228 |
| RBF SVM (20,000 subsample) | 0.405 | 0.222 |
| Proportional odds (ordinal baseline) | 0.404 | 0.210 |
| kNN (50,000 subsample) | 0.330 | 0.132 |
| Stratified random baseline | 0.201 | 0.001 |
| Majority-class baseline | 0.100 | 0.000 |

The simple linear models perform as well as the flexible ones, so the multinomial logistic
model was selected for its interpretability (test macro-F1 0.412, kappa 0.233).

## Repository layout

```
prep_data.R              one-off extraction: raw CDC XPT -> three analysis CSVs in data/
part1_plan_and_eda/      Part 1: project plan and exploratory data analysis (HTML, PDF)
part2_modelling/         Part 2: full modelling pipeline (rendered HTML, small cache)
final_report/            final report (HTML) and results/ with the saved model outputs
presentation/            slides (HTML), figures, transcript
```

All reports are self-contained HTML files: download one and open it in a browser. The R code
is inside each HTML (use the "Code" buttons to show it).

## Data

No data are included in this repository. The analysis uses the BRFSS 2022 SAS transport file
`LLCP2022.XPT` (about 1.2 GB) from the CDC:
<https://www.cdc.gov/brfss/annual_data/annual_2022.html>. Create a `data/` folder, place the
file in it and run `Rscript prep_data.R` from the repository root to extract the analysis
tables (written to `data/`, which is ignored by git).

Main R packages: tidyverse, caret, MASS, nnet, e1071, glmnet, mice, haven.

## Data source

Centers for Disease Control and Prevention. (2023). *Behavioral Risk Factor Surveillance
System survey data 2022* [Data set]. U.S. Department of Health and Human Services.
The data are public; they are not redistributed here because of their size.
