Saved outputs read by STAT5003_W01G05_Final_Report.Rmd through cached().

Each .rds file is the result of one cached() block in the report. If a file is
missing, the report recomputes it from the raw CSVs in ../data.
Delete the whole folder to rerun everything (many hours with 5 x 3 CV on a
16 GB laptop, 3 workers). Knit with env var REPORT_SMOKE=1 to test the full
pipeline on tiny data in a few minutes (writes to results_smoke/).

Where these numbers come from (all from the full 5 x 3 CV run of
../part2_modelling/STAT5003_Project_Part2.Rmd, output in ../part2_modelling/STAT5003_Project_Part2.html):
- bmi_boot, cramers_v, baseline_cv: copied from that run's cache (../part2_modelling/cache_part2).
- CV tables, test metrics, robustness, mice check, proportional-odds test and SVM
  tuning: transcribed from that run's HTML output (source_tables/*.csv).
- or_fit, LDA loadings, the multinomial test predictions and the selected weight decay (0):
  from test_for_part_2/cache_part2. These do not depend on the CV folds (fits on the full
  training set with the chosen settings) and reproduce the full-run HTML exactly
  (test macro-F1 0.412, kappa 0.233, LD1 loadings).
- Lasso one-SE result (drops 0 of 70 columns): checked on test_for_part_2/cache_part2/lasso.rds.
