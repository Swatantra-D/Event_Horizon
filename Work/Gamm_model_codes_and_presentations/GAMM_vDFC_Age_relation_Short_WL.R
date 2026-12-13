# =============================================================================
# Title:   Does Age have an independent effect on vDFC after accounting for
#          BOLD amplitude? Does this Age-vDFC relationship differ depending
#          on how vDFC is summarized (mean / median / SD)?
# Method:  Nested GAMM model comparison (mgcv), extending the BOLD-task-
#          dependence analysis to Age, then testing Age x Measure-type
#          interaction.
# Data:    merged_vdfc_SC_outliers_removed.csv  (n = 542 subjects; Cam-CAN IDs)
# -----------------------------------------------------------------------------
#
# PART A (per measure: mean, median, sd) -- "Does Age matter, given BOLD?"
#
#   Null model:  vDFC ~ s(BOLD, by=Condition) + Condition + Gender + s(Subject,re)
#                (Age adds nothing once BOLD is accounted for)
#
#   Full model:  vDFC ~ s(Age) + s(BOLD, by=Condition) + Condition + Gender + s(Subject,re)
#                (Age explains additional variance beyond BOLD amplitude)
#
#   -> fit separately for vdfc_mean, vdfc_median, vdfc_sd (Short window)
#

# =============================================================================


# =============================================================================
# 0. SETUP
# =============================================================================

required_pkgs <- c("tidyverse", "mgcv", "gratia", "itsadug")

new_pkgs <- required_pkgs[!(required_pkgs %in% installed.packages()[, "Package"])]
if (length(new_pkgs) > 0) install.packages(new_pkgs)

library(tidyverse)   # data wrangling
library(mgcv)        # GAMM fitting
library(gratia)      # modern smooth-term visualization / derivatives for mgcv
library(itsadug)     # compareML() -- convenience wrapper for nested GAMM comparison

set.seed(42)


# =============================================================================
# 1. IMPORT DATA
# =============================================================================
setwd("/media/cbdl/Pratika/Postdoc_Project/vDFC analysis/DK_atlas")
data_path <- "merged_vdfc_SC_outliers_removed.csv"   # update path as needed
raw <- read_csv(data_path, show_col_types = FALSE)

WINDOW <- "Short"  
MEASURES <- c("mean", "median", "sd")  


# =============================================================================
# 2. RESHAPE vDFC TO LONG FORMAT (all three measures, Short window, 3 tasks)
# =============================================================================

vdfc_cols <- raw %>%
  select(matches(paste0("^vdfc_(", paste(MEASURES, collapse = "|"), ")_.*_", WINDOW, "$"))) %>%
  names()

if (length(vdfc_cols) == 0) {
  stop(
    "No columns matched the pattern vdfc_<measure>_<task>_", WINDOW, ". ",
    "Check MEASURES and the WINDOW suffix against your actual column names."
  )
}

vdfc_long <- raw %>%
  select(Subject_ID, age, sex, all_of(vdfc_cols)) %>%
  pivot_longer(
    cols      = all_of(vdfc_cols),
    names_to  = "colname",
    values_to = "vDFC_value"
  ) %>%
  mutate(
    colname   = colname %>% str_remove("^vdfc_") %>% str_remove(paste0("_", WINDOW, "$")),
    Measure   = str_extract(colname, paste0("^(", paste(MEASURES, collapse = "|"), ")")),
    Condition = colname %>% str_remove(paste0("^", Measure, "_")),
    Measure   = factor(Measure, levels = MEASURES),
    Condition = factor(Condition, levels = c("rest", "movie", "smt")),
    Subject   = factor(Subject_ID),
    Gender    = factor(sex),
    Age       = age
  ) %>%
  select(Subject, Age, Gender, Condition, Measure, vDFC_value)


# =============================================================================
# 3. MERGE IN BOLD AMPLITUDE DATA (same for every Measure, varies by Condition)
# =============================================================================

bold_long <- raw %>%
  select(Subject_ID, starts_with("BOLD_Amplitude_")) %>%
  pivot_longer(
    cols      = starts_with("BOLD_Amplitude_"),
    names_to  = "Condition",
    values_to = "BOLD_amp"
  ) %>%
  mutate(
    Condition = Condition %>%
      str_remove("^BOLD_Amplitude_") %>%
      str_to_lower(),
    Condition = factor(Condition, levels = c("rest", "movie", "smt")),
    Subject   = factor(Subject_ID)
  ) %>%
  select(Subject, Condition, BOLD_amp)

df <- vdfc_long %>%
  left_join(bold_long, by = c("Subject", "Condition"))

if (all(is.na(df$BOLD_amp))) {
  stop(
    "BOLD_amp is entirely missing after the join -- check that Subject_ID ",
    "values and Condition labels line up between the vDFC and BOLD columns."
  )
}


# =============================================================================
# 4. DATA QUALITY CHECKS & COMPLETE-CASE FILTERING
# =============================================================================
# All models below (Part A per-measure and Part B combined) must be fit on
# consistent complete-case data for their respective comparisons to be valid.

cat("Missingness before filtering:\n")
print(colSums(is.na(df %>% select(vDFC_value, BOLD_amp, Age, Condition, Gender, Measure, Subject))))

df_model <- df %>%
  filter(complete.cases(select(., vDFC_value, BOLD_amp, Age, Condition, Gender, Measure, Subject)))

cat(sprintf(
  "\nRows retained: %d / %d (%.1f%%)\nUnique subjects retained: %d / %d\n",
  nrow(df_model), nrow(df),
  100 * nrow(df_model) / nrow(df),
  n_distinct(df_model$Subject), n_distinct(df$Subject)
))

df_model %>%
  group_by(Measure, Condition) %>%
  summarise(n = n(), vDFC_avg = mean(vDFC_value), .groups = "drop") %>%
  print(n = 50)


# =============================================================================
# PART A: DOES AGE MATTER, GIVEN BOLD? -- fit separately per vDFC measure
# =============================================================================
# For each measure (mean, median, sd), we fit the null/full pair exactly as
# specified in the task image:
#
#   Null: vDFC ~ s(BOLD, by=Condition) + Condition + Gender + s(Subject,re)
#   Full: vDFC ~ s(Age) + s(BOLD, by=Condition) + Condition + Gender + s(Subject,re)
#


fit_age_models <- function(measure_name, data, k_bold = 10, k_age = 10) {
  
  d <- data %>% filter(Measure == measure_name)
  
  null_model <- gam(
    vDFC_value ~ s(BOLD_amp, by = Condition, k = k_bold) +
      Condition +
      Gender +
      s(Subject, bs = "re"),
    data   = d,
    method = "ML"
  )
  
  full_model <- gam(
    vDFC_value ~ s(Age, k = k_age) +
      s(BOLD_amp, by = Condition, k = k_bold) +
      Condition +
      Gender +
      s(Subject, bs = "re"),
    data   = d,
    method = "ML"
  )
  
  full_model_reml <- gam(
    vDFC_value ~ s(Age, k = k_age) +
      s(BOLD_amp, by = Condition, k = k_bold) +
      Condition +
      Gender +
      s(Subject, bs = "re"),
    data   = d,
    method = "REML"
  )
  
  list(
    measure          = measure_name,
    data             = d,
    null_model       = null_model,
    full_model       = full_model,
    full_model_reml  = full_model_reml
  )
}

part_a_results <- map(MEASURES, ~ fit_age_models(.x, df_model))
names(part_a_results) <- MEASURES

# --- A1. Model comparisons per measure ---------------------------------

for (m in MEASURES) {
  
  res <- part_a_results[[m]]
  
  cat("\n=====================================================\n")
  cat(sprintf("Measure: vdfc_%s  --  Age effect test (given BOLD)\n", m))
  cat("=====================================================\n")
  
  cat("\n--- anova.gam: null (no Age) vs. full (+ Age) ---\n")
  print(anova(res$null_model, res$full_model, test = "Chisq"))
  
  cat("\n--- itsadug::compareML ---\n")
  print(compareML(res$null_model, res$full_model))
  
  cat("\n--- AIC / BIC ---\n")
  print(AIC(res$null_model, res$full_model))
  print(BIC(res$null_model, res$full_model))
  
  cat(sprintf("\n--- Full model summary (REML) -- vdfc_%s ---\n", m))
  print(summary(res$full_model_reml))
}


# --- A2. Diagnostics per measure ----------------------------------------

for (m in MEASURES) {
  res <- part_a_results[[m]]
  cat(sprintf("\n--- gam.check: vdfc_%s ---\n", m))
  gam.check(res$full_model_reml)
  cat(sprintf("\n--- concurvity: vdfc_%s ---\n", m))
  print(concurvity(res$full_model_reml, full = FALSE))
}

