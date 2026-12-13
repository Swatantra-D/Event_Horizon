# =============================================================================
# Title:   Is the relationship between vDFC and BOLD amplitude task-dependent?
# Method:  Nested GAMM model comparison (mgcv)
# Data:    merged_vdfc_SC_outliers_removed.csv  (n = 542 subjects; Cam-CAN style IDs)
# -----------------------------------------------------------------------------
# Models (as specified):
#
#   Null model:  vDFC ~ s(BOLD)             + Condition + Gender + s(Subject, bs = "re")
#                (BOLD affects vDFC the exact same way in all tasks)
#
#   Full model:  vDFC ~ s(BOLD, by=Condition) + Condition + Gender + s(Subject, bs = "re")
#                (BOLD affects vDFC differently depending on the task)
#
#   vDFC measure used : vdfc_mean
#   Window length used : Short
#   Task levels        : rest, movie, smt
# =============================================================================


# =============================================================================
# 0. SETUP
# =============================================================================

required_pkgs <- c("tidyverse", "mgcv", "gratia", "itsadug")

new_pkgs <- required_pkgs[!(required_pkgs %in% installed.packages()[, "Package"])]
if (length(new_pkgs) > 0) install.packages(new_pkgs)

library(tidyverse)   # data wrangling
library(mgcv)        # GAMM fitting
library(gratia)       # modern smooth-term visualization for mgcv objects
library(itsadug)      # compareML() — convenience wrapper for nested GAMM comparison

set.seed(42)


# =============================================================================
# 1. IMPORT DATA
# =============================================================================
setwd("/media/cbdl-pratika/CBDL/Pratika/Postdoc_Project/vDFC analysis/DK_atlas")

data_path <- "merged_vdfc_SC_outliers_removed.csv"   
raw <- read_csv(data_path, show_col_types = FALSE)


# =============================================================================
# 2. RESHAPE vDFC TO LONG FORMAT (vdfc_mean, Short window, 3 tasks)
# =============================================================================

WINDOW <- "Short"  

vdfc_long <- raw %>%
  select(Subject_ID, age, sex, ends_with(paste0("_", WINDOW))) %>%
  select(Subject_ID, age, sex, starts_with("vdfc_mean_")) %>%
  pivot_longer(
    cols      = starts_with("vdfc_mean_"),
    names_to  = "Condition",
    values_to = "vDFC_mean"
  ) %>%
  mutate(
    Condition = Condition %>%
      str_remove("^vdfc_mean_") %>%
      str_remove(paste0("_", WINDOW, "$")),
    Condition = factor(Condition, levels = c("rest", "movie", "smt")),
    Subject   = factor(Subject_ID),
    Gender    = factor(sex)
  ) %>%
  select(Subject, age, Gender, Condition, vDFC_mean)


# =============================================================================
# 3. MERGE IN BOLD AMPLITUDE DATA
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
      str_to_lower(),                                   # "Rest" -> "rest", etc.
    Condition = factor(Condition, levels = c("rest", "movie", "smt")),
    Subject   = factor(Subject_ID)
  ) %>%
  select(Subject, Condition, BOLD_amp)

df <- vdfc_long %>%
  left_join(bold_long, by = c("Subject", "Condition"))

if (all(is.na(df$BOLD_amp))) {
  stop(
    "BOLD_amp is entirely missing after the join — check that Subject_ID ",
    "values and Condition labels line up between the vDFC and BOLD columns."
  )
}

# =============================================================================
# 4. DATA QUALITY CHECKS & COMPLETE-CASE FILTERING
# =============================================================================
# Both models must be fit on an identical dataset for the model comparison
# in Section 6 to be valid, so we drop any row missing a required variable.

cat("Missingness before filtering:\n")
print(colSums(is.na(df %>% select(vDFC_mean, BOLD_amp, Condition, Gender, Subject))))

df_model <- df %>%
  filter(complete.cases(select(., vDFC_mean, BOLD_amp, Condition, Gender, Subject)))

cat(sprintf(
  "\nRows retained: %d / %d (%.1f%%)\nUnique subjects retained: %d / %d\n",
  nrow(df_model), nrow(df),
  100 * nrow(df_model) / nrow(df),
  n_distinct(df_model$Subject), n_distinct(df$Subject)
))

# Quick look at task-wise Ns and raw distribution
df_model %>%
  group_by(Condition) %>%
  summarise(n = n(),
            vDFC_mean_avg = mean(vDFC_mean), .groups = "drop")


# =============================================================================
# 5. FIT NULL AND FULL GAMMs
# =============================================================================

null_model <- gam(
  vDFC_mean ~ s(BOLD_amp, k = 10) +
    Condition +
    Gender +
    s(Subject, bs = "re"),
  data   = df_model,
  method = "ML"
)

full_model <- gam(
  vDFC_mean ~ s(BOLD_amp, by = Condition, k = 10) +
    Condition +
    Gender +
    s(Subject, bs = "re"),
  data   = df_model,
  method = "ML"
)


# =============================================================================
# 6. MODEL COMPARISON — is the vDFC-BOLD relationship task dependent?
# =============================================================================

# --- 6a. Likelihood-ratio test (nested models, chi-square approximation) ---
cat("\n--- anova.gam: null vs. full ---\n")
print(anova(null_model, full_model, test = "Chisq"))

# --- 6b. itsadug wrapper: purpose-built for exactly this GAMM comparison ---
cat("\n--- itsadug::compareML ---\n")
print(compareML(null_model, full_model))

# --- 6c. Information criteria (lower = better fit, penalized for complexity)
cat("\n--- AIC / BIC ---\n")
print(AIC(null_model, full_model))
print(BIC(null_model, full_model))


# =============================================================================
# 7. REFIT WINNING MODEL WITH REML FOR REPORTING
# =============================================================================
# ML is appropriate for model *selection*; once a model is chosen, refit with
# REML for the least-biased smoothing-parameter and variance-component
# estimates when *reporting* results.

full_model_reml <- gam(
  vDFC_mean ~ s(BOLD_amp, by = Condition, k = 10) +
    Condition +
    Gender +
    s(Subject, bs = "re"),
  data   = df_model,
  method = "REML"
)

cat("\n--- Full model summary (REML) ---\n")
print(summary(full_model_reml))


# =============================================================================
# 8. MODEL DIAGNOSTICS
# =============================================================================

cat("\n--- gam.check ---\n")
gam.check(full_model_reml)    

cat("\n--- concurvity (nonlinear analogue of collinearity) ---\n")
print(concurvity(full_model_reml, full = FALSE))

