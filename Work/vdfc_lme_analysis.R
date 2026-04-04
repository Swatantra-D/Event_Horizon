# ============================================================================
# Linear Mixed-Effects Model Analysis of V_dFC with Variance Decomposition
# Following Geerligs et al. (2015) framework
# ============================================================================

# Install required packages (uncomment to run)
# install.packages(c("lme4", "lmerTest", "car", "tidyverse", "ggplot2"))

library(lme4)
library(lmerTest)
library(car)
library(tidyverse)
library(ggplot2)

# ============================================================================
# 1. LOAD AND PREPARE DATA
# ============================================================================

# Assuming you have data in the following format:
# df: dataframe with columns:
#   - subject_id: subject identifier
#   - age: age in years
#   - sex: 0/1 or "M"/"F"
#   - mental_state: "rest", "task1", "task2" (mental_state factor with rest as reference)
#   - window_size: "short", "medium", "long", "xlarge" (window size factor with short as reference)
#   - V_dFC_mean: dependent variable (between-subject mean V_dFC for each window)
#   - framewise_displacement: mean FD per subject
#   - roi_id: region identifier (for parcellated analysis)
#   - V_dFC_contrib: V_dFC contribution of each region

# df <- read.csv("your_data.csv")

# Data preparation
df <- df %>%
  mutate(
    # Z-score age
    age_z = scale(age)[,1],
    
    # Factor specification with proper reference levels
    mental_state = factor(mental_state, levels = c("rest", "task1", "task2")),
    window_size = factor(window_size, levels = c("short", "medium", "long", "xlarge")),
    sex = as.factor(sex),
    subject_id = as.factor(subject_id),
    roi_id = as.factor(roi_id)
  )

# ============================================================================
# 2. PRIMARY LINEAR MIXED-EFFECTS MODEL
# ============================================================================

# Formula breakdown:
# V_dFC_mean ~ fixed effects + (random effects | grouping variable)
# Fixed effects: age_z, mental_state, window_size, and all two-way + three-way interactions
# Random effects: (mental_state | subject_id) - random slopes for mental_state
#                 (1 | subject_id) - random intercept
#                 (age_z | subject_id) - random slopes for age

primary_model <- lmer(
  V_dFC_mean ~ 
    # Main effects
    age_z + mental_state + window_size +
    # Two-way interactions
    age_z:mental_state + age_z:window_size + mental_state:window_size +
    # Three-way interaction
    age_z:mental_state:window_size +
    # Nuisance covariates
    sex + framewise_displacement +
    # Random effects: random slopes for mental_state and age per subject
    (mental_state | subject_id) + (age_z | subject_id),
  data = df,
  REML = TRUE,  # REML estimation for unbiased variance estimates
  control = lmerControl(optimizer = "bobyqa", optCtrl = list(maxfun = 100000))
)

# Get summary with Satterthwaite DF approximation
summary_primary <- summary(primary_model)
print(summary_primary)

# Extract fixed effects table with p-values and DF (Satterthwaite method)
fixed_effects <- as.data.frame(summary_primary$coefficients) %>%
  rownames_to_column("Effect") %>%
  rename(
    Estimate = Estimate,
    SE = `Std. Error`,
    df = `df`,
    t_value = `t value`,
    p_value = `Pr(>|t|)`
  )

print(fixed_effects)

# ============================================================================
# 3. EXTRACT VARIANCE COMPONENTS FOR DECOMPOSITION
# ============================================================================

# Random effects structure
random_effects <- ranef(primary_model)
subject_intercepts <- random_effects$subject_id[, "(Intercept)"]
subject_slopes_state <- random_effects$subject_id[, grep("mental_state", colnames(random_effects$subject_id))]

# Between-state variance component
# Extracted from the state × subject interaction
state_subject_variance <- var(rowMeans(subject_slopes_state, na.rm = TRUE), na.rm = TRUE)

# Trait-like variance component
# Between-subject variance in grand-mean V_dFC that correlates with age
grand_mean_vdfc <- df %>%
  group_by(subject_id, age) %>%
  summarise(V_dFC_grand_mean = mean(V_dFC_mean, na.rm = TRUE), .groups = 'drop')

# Correlation of grand-mean V_dFC with age
trait_age_corr <- cor.test(grand_mean_vdfc$V_dFC_grand_mean, grand_mean_vdfc$age)
trait_variance <- var(grand_mean_vdfc$V_dFC_grand_mean, na.rm = TRUE)

cat("\n=== VARIANCE DECOMPOSITION ===\n")
cat("Between-state variance component:", state_subject_variance, "\n")
cat("Trait-like variance component:", trait_variance, "\n")
cat("Age-trait correlation: r =", trait_age_corr$estimate, 
    ", p =", trait_age_corr$p.value, "\n")

# ============================================================================
# 4. CALCULATE PARTIAL ETA-SQUARED (EFFECT SIZES)
# ============================================================================

# Function to calculate partial eta-squared
partial_eta_squared <- function(model, term) {
  anova_table <- anova(model)
  rownames(anova_table) <- rownames(anova_table) %>% 
    str_trim() %>% 
    str_replace_all(" ", "_")
  
  if (!(term %in% rownames(anova_table))) {
    stop(paste("Term", term, "not found in model"))
  }
  
  SS_effect <- anova_table[term, "Sum Sq"]
  SS_error <- anova_table["Residual", "Sum Sq"]
  
  partial_eta_sq <- SS_effect / (SS_effect + SS_error)
  return(partial_eta_sq)
}

# Compute partial eta-squared for main effects and key interactions
effects_of_interest <- c("age_z", "mental_state", "window_size", 
                         "age_z:mental_state", "age_z:window_size", 
                         "mental_state:window_size")

effect_sizes <- data.frame(
  Effect = effects_of_interest,
  Partial_Eta_Sq = NA
)

for (i in seq_len(nrow(effect_sizes))) {
  tryCatch({
    effect_sizes$Partial_Eta_Sq[i] <- partial_eta_squared(primary_model, 
                                                          effects_of_interest[i])
  }, error = function(e) {
    message(paste("Could not compute effect size for", effects_of_interest[i]))
  })
}

print(effect_sizes)

# ============================================================================
# 5. MULTIPLE COMPARISONS CORRECTION (Holm-Bonferroni)
# ============================================================================

# Apply Holm-Bonferroni correction to p-values from fixed effects
fixed_effects <- fixed_effects %>%
  arrange(p_value) %>%
  mutate(
    p_holm = p.adjust(p_value, method = "holm"),
    significant = p_holm < 0.05
  )

cat("\n=== CORRECTED P-VALUES (Holm-Bonferroni) ===\n")
print(fixed_effects[, c("Effect", "p_value", "p_holm", "significant")])

# ============================================================================
# 6. PARCELLATED ANALYSIS (90 AAL REGIONS)
# ============================================================================

# Prepare for parcellated analysis
# Assuming df includes roi_id and V_dFC_contrib columns
parcellated_results <- data.frame(
  roi_id = character(),
  roi_name = character(),
  age_z_estimate = numeric(),
  age_z_p_value = numeric(),
  age_z_p_holm = numeric(),
  effect_size_age = numeric(),
  result_fdr = character(),
  stringsAsFactors = FALSE
)

# List of unique ROIs (assuming 90 AAL regions)
unique_rois <- unique(df$roi_id)

for (roi in unique_rois) {
  
  # Subset data for current ROI
  roi_data <- df %>% filter(roi_id == roi)
  
  if (nrow(roi_data) < 10) {
    # Skip if insufficient data
    warning(paste("Insufficient data for ROI:", roi))
    next
  }
  
  # Fit model for this ROI using V_dFC contribution
  tryCatch({
    roi_model <- lmer(
      V_dFC_contrib ~ 
        age_z + mental_state + window_size +
        age_z:mental_state + age_z:window_size + mental_state:window_size +
        age_z:mental_state:window_size +
        sex + framewise_displacement +
        (mental_state | subject_id) + (age_z | subject_id),
      data = roi_data,
      REML = TRUE,
      control = lmerControl(optimizer = "bobyqa")
    )
    
    # Extract age effect
    roi_summary <- summary(roi_model)
    age_row <- which(rownames(roi_summary$coefficients) == "age_z")
    
    if (length(age_row) > 0) {
      age_estimate <- roi_summary$coefficients[age_row, "Estimate"]
      age_pvalue <- roi_summary$coefficients[age_row, "Pr(>|t|)"]
      
      # Effect size
      roi_anova <- anova(roi_model)
      effect_size <- roi_anova["age_z", "Sum Sq"] / 
                     (roi_anova["age_z", "Sum Sq"] + roi_anova["Residual", "Sum Sq"])
      
      parcellated_results <- rbind(parcellated_results, data.frame(
        roi_id = roi,
        age_z_estimate = age_estimate,
        age_z_p_value = age_pvalue,
        effect_size_age = effect_size,
        stringsAsFactors = FALSE
      ))
    }
    
  }, error = function(e) {
    warning(paste("Error fitting model for ROI:", roi, "-", e$message))
  })
}

# Apply False Discovery Rate (FDR) correction
parcellated_results <- parcellated_results %>%
  mutate(
    p_fdr = p.adjust(age_z_p_value, method = "BH"),  # Benjamini-Hochberg FDR
    significant_fdr = p_fdr < 0.05
  ) %>%
  arrange(p_fdr)

cat("\n=== PARCELLATED ANALYSIS RESULTS (Top 10 significant regions by FDR) ===\n")
print(head(parcellated_results[parcellated_results$significant_fdr, ], 10))

# Count significant results
n_sig <- sum(parcellated_results$significant_fdr, na.rm = TRUE)
cat("\nTotal significant regions (FDR < 0.05):", n_sig, "/ 90\n")

# ============================================================================
# 7. VISUALIZATION
# ============================================================================

# Plot 1: Age effect across mental states and window sizes
plot_data <- df %>%
  group_by(age_z, mental_state, window_size) %>%
  summarise(V_dFC_mean = mean(V_dFC_mean, na.rm = TRUE), 
            SE = sd(V_dFC_mean, na.rm = TRUE) / sqrt(n()), 
            .groups = 'drop')

p1 <- ggplot(plot_data, aes(x = age_z, y = V_dFC_mean, color = mental_state)) +
  geom_point(alpha = 0.6) +
  geom_smooth(method = "lm", se = TRUE, alpha = 0.2) +
  facet_wrap(~window_size) +
  theme_minimal() +
  labs(title = "V_dFC vs Age by Mental State and Window Size",
       x = "Age (z-scored)", y = "V_dFC Mean",
       color = "Mental State") +
  theme(text = element_text(size = 12))

print(p1)

# Plot 2: Regional significance (Manhattan-like plot)
p2 <- ggplot(parcellated_results, aes(x = as.numeric(roi_id), y = -log10(p_fdr))) +
  geom_point(aes(color = significant_fdr), alpha = 0.7) +
  geom_hline(yintercept = -log10(0.05), linetype = "dashed", color = "red") +
  theme_minimal() +
  labs(title = "Parcellated Analysis: Age Effect Across 90 AAL Regions",
       x = "AAL Region Index", y = "-log10(FDR-corrected p-value)",
       color = "Significant (FDR < 0.05)") +
  theme(text = element_text(size = 12))

print(p2)

# ============================================================================
# 8. EXPORT RESULTS
# ============================================================================

# Write comprehensive results to file
write.csv(fixed_effects, "fixed_effects_results.csv", row.names = FALSE)
write.csv(effect_sizes, "effect_sizes.csv", row.names = FALSE)
write.csv(parcellated_results, "parcellated_analysis_results.csv", row.names = FALSE)

cat("\n=== ANALYSIS COMPLETE ===\n")
cat("Results saved to:\n")
cat("  - fixed_effects_results.csv\n")
cat("  - effect_sizes.csv\n")
cat("  - parcellated_analysis_results.csv\n")
