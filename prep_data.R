# ------------------------------------------------------------------
# prep_data.R  --  one-off extraction of the BRFSS 2022 analysis file
#
# Reads the raw CDC XPT (1.16 GB), keeps only the variables used in the
# report, recodes BRFSS's special missing codes, and writes three CSVs so
# the Rmd knits in seconds instead of minutes:
#
#   brfss_2022_analysis.csv  the analysis table
#   brfss_2022_levels.csv    factor levels and their order (CSV cannot
#                            carry these itself, so they are declared here
#                            and re-applied when the Rmd reads the data)
#   brfss_2022_meta.csv      row/feature counts quoted in the report
#
# Run once:  Rscript prep_data.R
# ------------------------------------------------------------------

suppressPackageStartupMessages({
  library(haven)
  library(dplyr)
  library(readr)
  library(tibble)
})

raw_path <- file.path("data", "LLCP2022.XPT")
out_path   <- file.path("data", "brfss_2022_analysis.csv")
levels_path <- file.path("data", "brfss_2022_levels.csv")
meta_path  <- file.path("data", "brfss_2022_meta.csv")

stopifnot(file.exists(raw_path))

keep <- c(
  "GENHLTH",                                        # target
  "PHYSHLTH", "MENTHLTH", "SLEPTIM1", "_BMI5", "_AGE80",   # numeric
  "SEXVAR", "EDUCA", "INCOME3", "EMPLOY1", "MARITAL", "_IMPRACE",
  "_SMOKER3", "_TOTINDA", "_RFDRHV8",               # behaviour
  "DIABETE4", "CVDCRHD4", "CVDINFR4", "CVDSTRK3", "CHCCOPD3",
  "ADDEPEV3", "CHCKDNY2", "HAVARTH4", "_ASTHMS1",   # chronic conditions
  "_HLTHPLN", "MEDCOST1", "CHECKUP1", "DIFFWALK",   # access / function
  "_STATE", "_LLCPWT"                               # design
)

message("Reading raw XPT (this takes a few minutes)...")
raw_all_names <- names(read_xpt(raw_path, n_max = 1))
n_features_raw <- length(raw_all_names)

raw <- read_xpt(raw_path, col_select = all_of(keep))
n_raw <- nrow(raw)
message("Raw rows: ", n_raw, " | raw columns in full file: ", n_features_raw)

# ---- helpers for BRFSS missing-code conventions -------------------
# 7 / 77 = "Don't know / Not sure", 9 / 99 = "Refused". Both are
# non-responses and must become NA, never a substantive category.
na_codes  <- function(x, codes) ifelse(x %in% codes, NA_real_, x)
yes_no    <- function(x) factor(dplyr::case_when(x == 1 ~ "Yes", x == 2 ~ "No"),
                                levels = c("No", "Yes"))

brfss <- raw %>%
  rename(BMI_raw = `_BMI5`, Age = `_AGE80`, Smoker_raw = `_SMOKER3`,
         Activity_raw = `_TOTINDA`, HeavyDrink_raw = `_RFDRHV8`,
         Asthma_raw = `_ASTHMS1`, Insurance_raw = `_HLTHPLN`,
         Race_raw = `_IMPRACE`, State = `_STATE`, Weight = `_LLCPWT`) %>%
  mutate(
    # ---- target ------------------------------------------------
    # ordered = TRUE: the five tiers are a ranked scale, and the EDA and the
    # evaluation plan both rely on that ordering. Declaring it here means the
    # Rmd can assert it on read instead of assuming it.
    General_Health = factor(
      na_codes(GENHLTH, c(7, 9)),
      levels = 1:5,
      labels = c("Excellent", "Very Good", "Good", "Fair", "Poor"),
      ordered = TRUE
    ),

    # ---- numeric predictors ------------------------------------
    # 88 = "None"; 77/99 = DK/Refused
    Physical_Health_Days = case_when(
      PHYSHLTH == 88            ~ 0,
      PHYSHLTH >= 1 & PHYSHLTH <= 30 ~ as.numeric(PHYSHLTH),
      TRUE                      ~ NA_real_
    ),
    Mental_Health_Days = case_when(
      MENTHLTH == 88            ~ 0,
      MENTHLTH >= 1 & MENTHLTH <= 30 ~ as.numeric(MENTHLTH),
      TRUE                      ~ NA_real_
    ),
    Sleep_Hours = case_when(
      SLEPTIM1 >= 1 & SLEPTIM1 <= 24 ~ as.numeric(SLEPTIM1),
      TRUE                           ~ NA_real_
    ),
    BMI = BMI_raw / 100,          # BRFSS stores BMI with 2 implied decimals
    Age = as.numeric(Age),        # 80 = "80 or older"

    # ---- demographics ------------------------------------------
    Sex = factor(case_when(SEXVAR == 1 ~ "Male", SEXVAR == 2 ~ "Female"),
                 levels = c("Female", "Male")),
    Education = factor(
      na_codes(EDUCA, 9), levels = 1:6,
      labels = c("No school", "Elementary", "Some high school",
                 "High school grad", "Some college", "College grad"),
      ordered = TRUE
    ),
    Income = factor(
      na_codes(INCOME3, c(77, 99)), levels = 1:11,
      labels = c("<10k", "10-15k", "15-20k", "20-25k", "25-35k", "35-50k",
                 "50-75k", "75-100k", "100-150k", "150-200k", "200k+"),
      ordered = TRUE
    ),
    # Income is our largest gap, and collapsing 77/99/blank into a single NA
    # would destroy the distinction the missingness argument rests on: a
    # refusal, a "don't know" and a question never asked are three different
    # mechanisms. Recorded here so it survives the CSV round-trip.
    Income_missing_reason = factor(
      case_when(
        INCOME3 == 77  ~ "Don't know",
        INCOME3 == 99  ~ "Refused",
        is.na(INCOME3) ~ "Not asked",
        TRUE           ~ "Observed"
      ),
      levels = c("Observed", "Refused", "Don't know", "Not asked")
    ),
    Employment = factor(
      na_codes(EMPLOY1, 9), levels = 1:8,
      labels = c("Employed", "Self-employed", "Out of work 1yr+",
                 "Out of work <1yr", "Homemaker", "Student",
                 "Retired", "Unable to work")
    ),
    Marital = factor(
      na_codes(MARITAL, 9), levels = 1:6,
      labels = c("Married", "Divorced", "Widowed", "Separated",
                 "Never married", "Unmarried couple")
    ),
    Race = factor(
      Race_raw, levels = 1:6,
      labels = c("White NH", "Black NH", "Asian NH", "AI/AN NH",
                 "Hispanic", "Other NH")
    ),

    # ---- health behaviours -------------------------------------
    Smoking_Status = factor(
      na_codes(Smoker_raw, 9), levels = 1:4,
      labels = c("Daily smoker", "Occasional smoker", "Former smoker",
                 "Never smoked")
    ),
    Physical_Activity = factor(
      case_when(Activity_raw == 1 ~ "Yes", Activity_raw == 2 ~ "No"),
      levels = c("No", "Yes")
    ),
    Heavy_Drinker = factor(
      case_when(HeavyDrink_raw == 1 ~ "No", HeavyDrink_raw == 2 ~ "Yes"),
      levels = c("No", "Yes")
    ),

    # ---- chronic conditions ------------------------------------
    # DIABETE4: 1 Yes, 2 Yes-but-pregnancy-only, 3 No, 4 Pre-diabetes
    Diabetes = factor(
      case_when(DIABETE4 == 1 ~ "Yes",
                DIABETE4 == 4 ~ "Pre-diabetes",
                DIABETE4 %in% c(2, 3) ~ "No"),
      levels = c("No", "Pre-diabetes", "Yes")
    ),
    Heart_Disease  = yes_no(CVDCRHD4),
    Heart_Attack   = yes_no(CVDINFR4),
    Stroke         = yes_no(CVDSTRK3),
    COPD           = yes_no(CHCCOPD3),
    Depression     = yes_no(ADDEPEV3),
    Kidney_Disease = yes_no(CHCKDNY2),
    Arthritis      = yes_no(HAVARTH4),
    Asthma = factor(
      na_codes(Asthma_raw, 9), levels = 1:3,
      labels = c("Current", "Former", "Never")
    ),

    # ---- healthcare access / function --------------------------
    Insurance = factor(
      case_when(Insurance_raw == 1 ~ "Yes", Insurance_raw == 2 ~ "No"),
      levels = c("No", "Yes")
    ),
    Cost_Barrier   = yes_no(MEDCOST1),
    Checkup = factor(
      case_when(CHECKUP1 == 1 ~ "Within 1 year",
                CHECKUP1 == 2 ~ "1-2 years",
                CHECKUP1 == 3 ~ "2-5 years",
                CHECKUP1 == 4 ~ "5+ years",
                CHECKUP1 == 8 ~ "Never"),
      levels = c("Within 1 year", "1-2 years", "2-5 years", "5+ years", "Never")
    ),
    Difficulty_Walking = yes_no(DIFFWALK)
  ) %>%
  select(General_Health,
         # numeric
         BMI, Age, Physical_Health_Days, Mental_Health_Days, Sleep_Hours,
         # demographic
         Sex, Age, Education, Income, Income_missing_reason,
         Employment, Marital, Race,
         # behaviour
         Smoking_Status, Physical_Activity, Heavy_Drinker,
         # conditions
         Diabetes, Heart_Disease, Heart_Attack, Stroke, COPD, Depression,
         Kidney_Disease, Arthritis, Asthma,
         # access
         Insurance, Cost_Barrier, Checkup, Difficulty_Walking,
         # design
         State, Weight)

n_target_missing <- sum(is.na(brfss$General_Health))
brfss <- brfss %>% filter(!is.na(General_Health))

meta <- tibble(
  n_raw            = n_raw,
  n_features_raw   = n_features_raw,
  n_target_missing = n_target_missing,
  n_analysis       = nrow(brfss),
  extracted_on     = as.character(Sys.Date())
)

# A CSV stores factors as bare text, losing both the level set and the
# ordering of Income and Education. We therefore export the level
# definitions alongside the data and re-apply them on read, so nothing is
# lost and the levels stay human-readable rather than buried in a binary.
level_spec <- bind_rows(lapply(names(brfss), function(v) {
  x <- brfss[[v]]
  if (!is.factor(x)) return(NULL)
  tibble(variable = v, order = seq_along(levels(x)),
         level = levels(x), ordered = is.ordered(x))
}))

write_csv(brfss, out_path, na = "")
write_csv(level_spec, levels_path)
write_csv(meta, meta_path)

message("Saved: ", out_path, "  (", nrow(brfss), " rows x ", ncol(brfss), " cols)")
message("Saved: ", levels_path, "  (", nrow(level_spec), " level definitions)")
message("Target non-response removed: ", n_target_missing)
print(round(100 * prop.table(table(brfss$General_Health)), 2))
