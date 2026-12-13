# =========================================================================
# OBJECTIVE: Test if the effect of Age on vDFC differs across tasks,
# while controlling for condition-specific BOLD amplitude and Sex.
# Includes FDR correction and advanced post-hoc curve analyses.
# =========================================================================

# 1. Load Required Libraries
library(dplyr)
library(tidyr)
library(mgcv)
library(ggplot2)
library(gratia)
library(emmeans) # NEW: For testing baseline marginal means

# 2. Data Preparation
setwd("/media/cbdl/Pratika/vDFC analysis")
df_wide <- read.csv("vDFC_SC_BOLD_merged_632.csv")

df_long <- df_wide %>%
  rename(
    vDFC_Rest = vdfc_mean_rest_short,
    vDFC_Movie = vdfc_mean_movie_short,
    vDFC_SMT = vdfc_mean_smt_short,
    BOLD_Rest = Average_Amplitude_Rest,
    BOLD_Movie = Average_Amplitude_Movie,
    BOLD_SMT = Average_Amplitude_SMT
  ) %>%
  pivot_longer(
    cols = matches("vDFC_|BOLD_"),
    names_to = c(".value", "Condition"),
    names_sep = "_"
  ) %>%
  mutate(
    Subject_ID = as.factor(Subject_ID),
    Condition = as.factor(Condition),
    Sex = as.factor(Sex) 
  )

# =========================================================================
# 3. Fit the GAMMs (MUST USE "ML" FOR ANOVA COMPARISON)
# =========================================================================

# Model 1: Null Model (Age effect is universal/identical across all tasks)
m1 <- bam(
  vDFC ~ Condition + Sex + 
    s(Age, k=10) + 
    s(BOLD, by=Condition, k=10) + 
    s(Subject_ID, bs="re"),
  data = df_long,
  method = "ML"
)

# Model 2: Full Model (Age effect changes depending on the task)
m2 <- bam(
  vDFC ~ Condition + Sex + 
    s(Age, by=Condition, k=10) + 
    s(BOLD, by=Condition, k=10) + 
    s(Subject_ID, bs="re"),
  data = df_long,
  method = "ML"
)

# =========================================================================
# 4. Statistical Model Comparison 
# =========================================================================

cat("\n--- Model summaries ---\n")
summary(m1)
summary(m2)

cat("\n--- Formal ANOVA Model Comparison (Likelihood Ratio Test) ---\n")
model_comparison <- anova(m1, m2, test="Chisq")
print(model_comparison)

cat("\n--- AIC Comparison ---\n")
print(AIC(m1, m2))

# =========================================================================
# 5. Extract Statistics & Apply FDR Correction for Plot Labels
# =========================================================================

model_sum <- summary(m2)

# Extract raw p-values specifically for the three Age trajectories
raw_age_pvals <- c(
  Movie = model_sum$s.table["s(Age):ConditionMovie", "p-value"],
  Rest  = model_sum$s.table["s(Age):ConditionRest", "p-value"],
  SMT   = model_sum$s.table["s(Age):ConditionSMT", "p-value"]
)

# Apply Benjamini-Hochberg FDR Correction
fdr_age_pvals <- p.adjust(raw_age_pvals, method = "fdr")

# Update function to safely pull EDF and the new FDR-corrected p-value
get_stats <- function(condition_name) {
  smooth_name <- paste0("s(Age):Condition", condition_name)
  edf <- model_sum$s.table[smooth_name, "edf"]
  pval_fdr <- fdr_age_pvals[condition_name]
  
  p_text <- ifelse(pval_fdr < 0.001, "FDR p < 0.001 ***", paste0("FDR p = ", round(pval_fdr, 3)))
  return(sprintf("EDF: %.2f | %s", edf, p_text))
}

# Create a label data frame for the plot
text_x_position <- max(df_long$Age, na.rm = TRUE) * 0.75 

p_labels <- data.frame(
  Condition = factor(c("Movie", "Rest", "SMT"), levels = levels(df_long$Condition)),
  x_pos = c(text_x_position, text_x_position, text_x_position),
  y_pos = c(0.38, 0.30, 0.26), 
  label = c(get_stats("Movie"), get_stats("Rest"), get_stats("SMT"))
)

# =========================================================================
# 6. Generate Predicted Values
# =========================================================================

dummy_data <- expand.grid(
  Age = seq(min(df_long$Age, na.rm = TRUE), max(df_long$Age, na.rm = TRUE), length.out = 200),
  Condition = factor(c("Movie", "Rest", "SMT"), levels = levels(df_long$Condition)),
  Sex = df_long$Sex[1], 
  Subject_ID = df_long$Subject_ID[1] 
)

dummy_data$BOLD <- mean(df_long$BOLD, na.rm = TRUE)

preds <- predict(m2, newdata = dummy_data, type = "response", se.fit = TRUE, exclude = "s(Subject_ID)")

dummy_data$predicted_vDFC <- preds$fit
dummy_data$upper_CI <- preds$fit + (1.96 * preds$se.fit)
dummy_data$lower_CI <- preds$fit - (1.96 * preds$se.fit)

# =========================================================================
# 7. Build and Save the Dark-Themed Plot
# =========================================================================

age_interaction_plot_dark <- ggplot(dummy_data, aes(x = Age, y = predicted_vDFC, color = Condition, fill = Condition)) +
  geom_line(linewidth = 1.2) +
  geom_ribbon(aes(ymin = lower_CI, ymax = upper_CI), alpha = 0.2, color = NA) +
  geom_text(
    data = p_labels, 
    aes(x = x_pos, y = y_pos, label = label, color = Condition), 
    inherit.aes = FALSE,
    fontface = "bold", size = 4.5, hjust = 0, show.legend = FALSE
  ) +
  labs(
    title = "Predicted vDFC Trajectories by Age across Cognitive States",
    subtitle = "vDFC ~ s(Age|Condition) + s(BOLD|Condition) + Condition + Gender + RE",
    x = "Age (Years)",
    y = "Predicted vDFC",
    color = "Cognitive States",
    fill = "Cognitive States"
  ) +
  scale_color_manual(values = c("Movie" = "#E69F00", "Rest" = "#56B4E9", "SMT" = "#009E73")) +
  scale_fill_manual(values = c("Movie" = "#E69F00", "Rest" = "#56B4E9", "SMT" = "#009E73")) +
  theme_minimal(base_size = 14) +
  theme(
    plot.background = element_rect(fill = "black", color = NA),
    panel.background = element_rect(fill = "black", color = NA),
    legend.background = element_rect(fill = "black", color = NA),
    legend.key = element_rect(fill = "black", color = NA),
    text = element_text(color = "white"),
    plot.title = element_text(face = "bold", size = 16, color = "white"),
    plot.subtitle = element_text(color = "gray70"),
    axis.text = element_text(color = "gray80"),
    axis.title = element_text(face = "bold", color = "white"),
    legend.text = element_text(color = "white"),
    legend.title = element_text(color = "white"),
    legend.position = "bottom",
    panel.grid.major = element_line(color = "gray30", linewidth = 0.3),
    panel.grid.minor = element_line(color = "gray15", linewidth = 0.2)
  )

print(age_interaction_plot_dark)

ggsave(
  filename = "Predicted_vDFC_Trajectories_by_Age.png", 
  plot = age_interaction_plot_dark, 
  width = 10, height = 6, dpi = 300, bg = "black"
)

# =========================================================================
# 8. POST-HOC ANALYSES
# =========================================================================

cat("\n=========================================================================\n")
cat("POST-HOC 1: DIFFERENCE SMOOTHS (Dark Theme)\n")
cat("=========================================================================\n")
# This subtracts the condition curves from each other to see exactly where they diverge.
# If the 95% CI of the difference excludes zero, the trajectories are significantly different.

# 1. Compute Smooths & Define Significance
# ----------------------------------------------------------------------------
diff_smooths <- difference_smooths(m2, smooth = "s(Age)") %>%
  as.data.frame() %>%
  mutate(
    significant = (.lower_ci > 0 | .upper_ci < 0),
    Comparison = paste(.level_1, "-", .level_2)
  )

# 2. Extract Significant Intervals & Summaries
# ----------------------------------------------------------------------------
sig_intervals <- diff_smooths %>%
  group_by(Comparison, .level_1, .level_2) %>%
  mutate(interval_id = cumsum(c(TRUE, diff(significant) != 0))) %>%
  filter(significant) %>%
  group_by(Comparison, .level_1, .level_2, interval_id) %>%
  summarise(
    start_age = min(Age),
    end_age   = max(Age),
    n_points  = n(),
    mean_diff = mean(.diff),
    label     = sprintf("%.1f - %.1f yrs", min(Age), max(Age)),
    .groups   = "drop"
  )

summary_table <- diff_smooths %>%
  group_by(Comparison) %>%
  summarise(
    n_sig = sum(significant),
    pct_sig = round(100 * mean(significant), 1)
  )

# Output Results
cat("\n--- SIGNIFICANT AGE INTERVALS ---\n")
print(sig_intervals)
write.csv(sig_intervals, "Age_Interval_Differences.csv", row.names = FALSE)

cat("\n--- SUMMARY OF SIGNIFICANT DIFFERENCES ---\n")
print(summary_table)

# 3. Publication-Quality Plot (Dark Theme)
# ----------------------------------------------------------------------------
p_diff_dark <- ggplot(diff_smooths, aes(x = Age)) +
  
  # Significant age windows (Gold bands)
  geom_rect(
    data = sig_intervals,
    aes(xmin = start_age, xmax = end_age, ymin = -Inf, ymax = Inf),
    inherit.aes = FALSE, fill = "#FFD700", alpha = 0.18
  ) +
  
  # Confidence intervals & Difference smooth
  geom_ribbon(aes(ymin = .lower_ci, ymax = .upper_ci), fill = "grey45", alpha = 0.50) +
  geom_line(aes(y = .diff), color = "white", linewidth = 1.4) +
  geom_hline(yintercept = 0, color = "#00BFFF", linewidth = 0.9, linetype = "dashed") +
  
  # Age interval labels
  geom_text(
    data = sig_intervals,
    aes(x = (start_age + end_age) / 2, y = Inf, label = label),
    inherit.aes = FALSE, color = "gold", fontface = "bold", size = 4, vjust = 1.5
  ) +
  
  facet_wrap(~Comparison, scales = "free_y", nrow = 1) +
  labs(
    title = "Pairwise Differences Between Age Trajectories",
    subtitle = "Gold bands indicate significant age intervals where trajectories differ",
    x = "Age (years)", y = "Difference in smooth effect"
  ) +
  
  # Compact Theme Styling
  theme_minimal(base_size = 15) +
  theme(
    text              = element_text(color = "white"),
    plot.background   = element_rect(fill = "black", color = NA),
    panel.background  = element_rect(fill = "black", color = NA),
    strip.background  = element_rect(fill = "grey15", color = "white"),
    plot.title        = element_text(face = "bold", size = 18),
    plot.subtitle     = element_text(color = "grey80", size = 13),
    strip.text        = element_text(face = "bold", size = 13, color = "white"),
    axis.title        = element_text(face = "bold"),
    axis.text         = element_text(color = "grey85"),
    panel.grid.major  = element_line(color = "grey25", linewidth = 0.3),
    panel.grid.minor  = element_line(color = "grey15", linewidth = 0.2)
  )

print(p_diff_dark)

ggsave("Difference_Smooths_DarkTheme.png", p_diff_dark, width = 12, height = 4.5, dpi = 600, bg = "black")



cat("\n=========================================================================\n")
cat("POST-HOC 2: FIRST DERIVATIVES (When is it declining?)\n")
cat("=========================================================================\n")


# 1. Load Required Libraries Once
library(gratia)
library(dplyr)
library(ggplot2)

# 2. Calculate derivatives and immediately flag significant regions
age_derivatives <- derivatives(m2, select = "s(Age)", partial_match = TRUE) %>%
  mutate(Significance = ifelse(.upper_ci < 0, "Significant Decline", "Non-Significant"))

# 3. Summarize significant ranges and prepare dynamic plot labels in one step
summary_ranges <- age_derivatives %>%
  filter(Significance == "Significant Decline") %>%
  group_by(Condition) %>%
  summarise(
    Age_Start = min(Age),
    Age_End = max(Age),
    Max_Decline_Rate = min(.derivative), 
    .groups = "drop"
  ) %>%
  mutate(
    # Create the text label
    label_text = sprintf("Maximum decline rate :\n %.5f", Max_Decline_Rate),
    # Adjust these X and Y coordinates if the text overlaps the lines!
    x_pos = 53,      # Centered on the X axis
    y_pos = 0.0004   # Placed near the top of the Y axis
  )

cat("\n--- Age Ranges of Significant Decline per Condition ---\n")
print(summary_ranges)

# =========================================================================
# 4. Build the Publication-Ready Custom Plot
# =========================================================================

labeled_deriv_plot <- ggplot(age_derivatives, aes(x = Age)) +
  
  # Lines and Ribbons
  geom_hline(yintercept = 0, linetype = "dashed", color = "white", linewidth = 0.8) +
  geom_ribbon(aes(ymin = .lower_ci, ymax = .upper_ci, fill = Significance), alpha = 0.3) +
  geom_line(aes(y = .derivative), color = "#00FFFF", linewidth = 1.2) +
  facet_wrap(~ Condition) +
  
  # Custom Text Labels (using the summarized data)
  geom_text(
    data = summary_ranges, 
    aes(x = x_pos, y = y_pos, label = label_text), 
    color = "white", fontface = "bold", size = 3.5
  ) +
  
  # Colors, Labels, and Theme
  scale_fill_manual(values = c("Significant Decline" = "#FF004D", "Non-Significant" = "gray50")) +
  labs(
    title = "Rate of Change (First Derivative) of vDFC across the Lifespan",
    subtitle = "Red shading indicates periods where decline is statistically significant (95% CI < 0)",
    x = "Age (Years)", y = "Estimated Slope (.derivative)"
  ) +
  theme_minimal(base_size = 14) +
  theme(
    plot.background = element_rect(fill = "black", color = NA),
    panel.background = element_rect(fill = "gray10", color = NA),
    strip.background = element_rect(fill = "gray20", color = NA),
    strip.text = element_text(color = "white", face = "bold", size = 14),
    text = element_text(color = "white"),
    axis.text = element_text(color = "gray80"),
    panel.grid.major = element_line(color = "gray30", linewidth = 0.3),
    panel.grid.minor = element_blank(),
    legend.position = "bottom",
    legend.background = element_rect(fill = "black"),
    legend.text = element_text(color = "white")
  )

# Display & Save
print(labeled_deriv_plot)
ggsave("Rate_of_change_of_vDFC_across_lifespan.png", plot = labeled_deriv_plot, width = 12, height = 6, dpi = 300, bg = "black")



cat("\n=========================================================================\n")
cat("POST-HOC 3: ESTIMATED MARGINAL MEANS (Baseline Differences)\n")
cat("=========================================================================\n")
# This runs formal pairwise comparisons on the baseline (Intercept) shifts of the conditions,
# independently of Age and BOLD, and applies Tukey/FDR correction automatically.

baseline_emms <- emmeans(m2, specs = pairwise ~ Condition, adjust = "fdr")
print(baseline_emms)

# =========================================================================
# 9. PLOT ESTIMATED MARGINAL MEANS (Baseline Differences)
# =========================================================================

# Load the significance bracket package
library(ggsignif)

# Extract the data frame of means and confidence intervals from the emmeans object
emms_df <- as.data.frame(baseline_emms$emmeans)

# Build the Bar Chart with Error Bars
baseline_plot_dark <- ggplot(emms_df, aes(x = Condition, y = emmean, fill = Condition)) +
  
  # Add the bars
  geom_bar(stat = "identity", width = 0.6, color = NA, alpha = 0.9) +
  
  # Add the 95% Confidence Interval error bars
  geom_errorbar(aes(ymin = lower.CL, ymax = upper.CL), 
                width = 0.15, color = "white", linewidth = 1) +
  
  # NEW: Add the Significance Brackets
  # We map the exact FDR p-values from your contrast output
  geom_signif(
    comparisons = list(c("Rest", "SMT"), c("Movie", "Rest"), c("Movie", "SMT")),
    annotations = c("FDR p = 0.002**", "FDR p < 0.001***", "FDR p < 0.001***"),
    y_position = c(0.31, 0.37, 0.39), # The heights of the brackets
    color = "white", 
    textsize = 4.5,
    vjust = -0.2
  ) +
  
  # NEW: Add finely spaced Y-axis ticks (every 0.01 units)
  scale_y_continuous(breaks = seq(0.25, 0.40, by = 0.01)) +
  
  # Labels and scales
  labs(
    title = "Baseline vDFC Differences Across Cognitive States",
    y = "Estimated Marginal Mean vDFC",
    x = "Cognitive Task"
  ) +
  
  # Match the colors from your trajectory plot
  scale_fill_manual(values = c("Movie" = "#E69F00", "Rest" = "#56B4E9", "SMT" = "#009E73")) +
  
  # Dark Theme
  theme_minimal(base_size = 14) +
  theme(
    plot.background = element_rect(fill = "black", color = NA),
    panel.background = element_rect(fill = "black", color = NA),
    text = element_text(color = "white"),
    axis.text.x = element_text(color = "gray80", size = 14, face = "bold"),
    axis.text.y = element_text(color = "gray80", size = 11),
    axis.title = element_text(face = "bold", color = "white", size = 14),
    legend.position = "none",
    
    # NEW: Enhanced grid lines to easily track bar height across the plot
    panel.grid.major.y = element_line(color = "gray40", linewidth = 0.4),
    panel.grid.minor = element_blank(),
    panel.grid.major.x = element_blank()
  ) +
  
  # Zoom in on the y-axis to emphasize the differences and make room for brackets
  coord_cartesian(ylim = c(0.25, 0.40)) 

# Display the plot
print(baseline_plot_dark)

# Save the plot
ggsave("Baseline_vDFC_Differences_across_tasks.png", plot = baseline_plot_dark, 
       width = 8, height = 7, dpi = 300, bg = "black")

