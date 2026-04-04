# ============================================================================
# Linear Mixed-Effects Model Analysis of V_dFC 
# WITHOUT Movement Parameters (Framewise Displacement)
# ============================================================================

library(lme4)
library(lmerTest)
library(car)
library(tidyverse)
library(ggplot2)

# ============================================================================
# 1. LOAD AND PREPARE DATA
# ============================================================================

# df: dataframe with columns:
#   - subject_id: subject identifier
#   - age: age in years
#   - sex: 0/1 or "M"/"F"
#   - mental_state: "rest", "task1", "task2"
#   - window_size: "short", "medium", "long", "xlarge"
#   - V_dFC_mean: dependent variable
#   - roi_id: region identifier (for parcellated analysis)
#   - V_dFC_contrib: V_dFC contribution of each region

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

cat("\n=== Data Summary (NO MOTION PARAMETERS) ===\n")
cat("N subjects:", nlevels(df$subject_id), "\n")
cat("N observations:", nrow(df), "\n")
cat("Mental states:", levels(df$mental_state), "\n")
cat("Window sizes:", levels(df$window_size), "\n")

# ============================================================================
# 2. PRIMARY LINEAR MIXED-EFFECTS MODEL (WITHOUT FD COVARIATE)
# ============================================================================

cat("\n=== Fitting Linear Mixed Model ===\n")

primary_model <- lmer(
  V_dFC_mean ~ 
    # Main effects
    age_z + mental_state + window_size +
    # Two-way interactions
    age_z:mental_state + age_z:window_size + mental_state:window_size +
    # Three-way interaction
    age_z:mental_state:window_size +
    # SIMPLIFIED: Only sex as covariate (no framewise_displacement)
    sex +
    # Random effects
    (mental_state | subject_id) + (age_z | subject_id),
  data = df,
  REML = TRUE,
  control = lmerControl(optimizer = "bobyqa", optCtrl = list(maxfun = 100000))
)

summary_primary <- summary(primary_model)
print(summary_primary)

# Extract fixed effects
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
# 3. VARIANCE COMPONENTS
# ============================================================================

cat("\n=== Variance Decomposition ===\n")

random_effects <- ranef(primary_model)
subject_slopes_state <- random_effects$subject_id[, grep("mental_state", colnames(random_effects$subject_id))]

# Between-state variance
state_subject_variance <- var(rowMeans(subject_slopes_state, na.rm = TRUE), na.rm = TRUE)

# Trait-like variance
grand_mean_vdfc <- df %>%
  group_by(subject_id, age) %>%
  summarise(V_dFC_grand_mean = mean(V_dFC_mean, na.rm = TRUE), .groups = 'drop')

trait_age_corr <- cor.test(grand_mean_vdfc$V_dFC_grand_mean, grand_mean_vdfc$age)
trait_variance <- var(grand_mean_vdfc$V_dFC_grand_mean, na.rm = TRUE)

cat("Between-state variance:", state_subject_variance, "\n")
cat("Trait-like variance:", trait_variance, "\n")
cat("Trait-age correlation: r =", trait_age_corr$estimate, 
    ", p =", trait_age_corr$p.value, "\n")

# ============================================================================
# 4. EFFECT SIZES (PARTIAL ETA-SQUARED)
# ============================================================================

cat("\n=== Effect Sizes (Partial Eta-Squared) ===\n")

partial_eta_squared <- function(model, term) {
  anova_table <- anova(model)
  rownames(anova_table) <- rownames(anova_table) %>% 
    str_trim() %>% 
    str_replace_all(" ", "_")
  
  if (!(term %in% rownames(anova_table))) {
    return(NA)
  }
  
  SS_effect <- anova_table[term, "Sum Sq"]
  SS_error <- anova_table["Residual", "Sum Sq"]
  
  partial_eta_sq <- SS_effect / (SS_effect + SS_error)
  return(partial_eta_sq)
}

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

cat("\n=== Corrected P-Values (Holm-Bonferroni) ===\n")

fixed_effects <- fixed_effects %>%
  arrange(p_value) %>%
  mutate(
    p_holm = p.adjust(p_value, method = "holm"),
    significant = p_holm < 0.05
  )

print(fixed_effects[, c("Effect", "p_value", "p_holm", "significant")])

# ============================================================================
# 6. PARCELLATED ANALYSIS (90 AAL REGIONS)
# ============================================================================

cat("\n=== Parcellated Analysis (90 AAL Regions) ===\n")

unique_rois <- unique(df$roi_id)
parcellated_results <- data.frame()

for (roi in unique_rois) {
  
  roi_data <- df %>% filter(roi_id == roi)
  
  if (nrow(roi_data) < 10) {
    next
  }
  
  tryCatch({
    roi_model <- lmer(
      V_dFC_contrib ~ 
        age_z + mental_state + window_size +
        age_z:mental_state + age_z:window_size + mental_state:window_size +
        age_z:mental_state:window_size +
        sex +  # No framewise_displacement
        (mental_state | subject_id) + (age_z | subject_id),
      data = roi_data,
      REML = TRUE,
      control = lmerControl(optimizer = "bobyqa")
    )
    
    roi_summary <- summary(roi_model)
    age_row <- which(rownames(roi_summary$coefficients) == "age_z")
    
    if (length(age_row) > 0) {
      age_estimate <- roi_summary$coefficients[age_row, "Estimate"]
      age_pvalue <- roi_summary$coefficients[age_row, "Pr(>|t|)"]
      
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
    # Silently skip
  })
}

# Apply FDR correction
parcellated_results <- parcellated_results %>%
  mutate(
    p_fdr = p.adjust(age_z_p_value, method = "BH"),
    significant_fdr = p_fdr < 0.05
  ) %>%
  arrange(p_fdr)

cat("\n=== Significant Regions (FDR < 0.05) ===\n")
sig_regions <- parcellated_results[parcellated_results$significant_fdr, ]
if (nrow(sig_regions) > 0) {
  print(head(sig_regions, 10))
} else {
  cat("No significant regions found at FDR < 0.05\n")
}

n_sig <- sum(parcellated_results$significant_fdr, na.rm = TRUE)
cat("\nTotal significant regions: ", n_sig, " / 90\n", sep = "")

# ============================================================================
# 7. VISUALIZATION
# ============================================================================

cat("\nGenerating visualizations...\n")

# Figure 1: Age effect by mental state and window size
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
  labs(title = "V_dFC vs Age by Mental State and Window Size\n(NO MOTION CORRECTION)",
       x = "Age (z-scored)", y = "V_dFC Mean",
       color = "Mental State") +
  theme(text = element_text(size = 12))

print(p1)

# Figure 2: Regional significance
p2 <- ggplot(parcellated_results, aes(x = as.numeric(roi_id), y = -log10(p_fdr))) +
  geom_point(aes(color = significant_fdr), alpha = 0.7, size = 2) +
  geom_hline(yintercept = -log10(0.05), linetype = "dashed", color = "red", linewidth = 1) +
  scale_color_manual(values = c("FALSE" = "gray", "TRUE" = "red")) +
  theme_minimal() +
  labs(title = "Age Effect Across 90 AAL Regions (FDR-corrected)\n(NO MOTION CORRECTION)",
       x = "AAL Region Index", y = "-log10(FDR p-value)",
       color = "Significant") +
  theme(text = element_text(size = 12),
        legend.position = "bottom")

print(p2)

# ============================================================================
# 8. IMPORTANT NOTE: MOTION CONSIDERATIONS
# ============================================================================

cat("\n=== IMPORTANT NOTE ===\n")
cat("This analysis was run WITHOUT movement parameters.\n")
cat("Consider the following:\n\n")

cat("1. POTENTIAL CONFOUNDING:\n")
cat("   Motion artifacts could inflate or deflate effect sizes\n")
cat("   Age might correlate with motion (older → more movement)\n")
cat("   Mental state might affect movement (task → less motion)\n\n")

cat("2. SENSITIVITY ANALYSIS RECOMMENDATIONS:\n")
cat("   - Check if results correlate with motion (if available later)\n")
cat("   - Compare with motion-corrected models\n")
cat("   - Exclude high-motion subjects as sensitivity check\n\n")

cat("3. REPORTING:\n")
cat("   Report that motion parameters were not available/included\n")
cat("   Acknowledge as a limitation in manuscript\n")
cat("   Consider whether results are robust to motion artifacts\n\n")

# ============================================================================
# 9. EXPORT RESULTS
# ============================================================================

write.csv(fixed_effects, "fixed_effects_results_NO_MOTION.csv", row.names = FALSE)
write.csv(effect_sizes, "effect_sizes_NO_MOTION.csv", row.names = FALSE)
write.csv(parcellated_results, "parcellated_analysis_results_NO_MOTION.csv", row.names = FALSE)

cat("\n=== ANALYSIS COMPLETE (NO MOTION PARAMETERS) ===\n")
cat("Results saved with '_NO_MOTION' suffix\n")
