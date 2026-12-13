# =========================================================================
# OBJECTIVE: Test if the effect of Age on vDFC differs across tasks,
# while controlling for condition-specific BOLD amplitude and Sex.
# =========================================================================

# 1. Load Required Libraries
library(dplyr)
library(tidyr)
library(mgcv)
library(ggplot2)

# 2. Data Preparation
setwd("/media/cbdl-pratika/CBDL/Pratika/vDFC analysis")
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
# 4. Statistical Model Comparison (Answering the Hypothesis)
# =========================================================================

cat("\n--- Formal ANOVA Model Comparison (Likelihood Ratio Test) ---\n")
# If p < 0.05, the age effect significantly differs across tasks.
model_comparison <- anova(m1, m2, test="Chisq")
print(model_comparison)

cat("\n--- AIC Comparison ---\n")
# Lower AIC is better. A drop of > 2 supports m2.
AIC(m1, m2)

# =========================================================================
# 5. Extract Statistics & Prepare for Plotting
# =========================================================================

# Extract summary of the winning interaction model
model_sum <- summary(m2)

# Function to safely pull EDF and p-value for a specific condition's Age smooth
get_stats <- function(condition_name) {
  smooth_name <- paste0("s(Age):Condition", condition_name)
  
  edf <- model_sum$s.table[smooth_name, "edf"]
  pval <- model_sum$s.table[smooth_name, "p-value"]
  
  p_text <- ifelse(pval < 0.001, "p < 0.001 ***", paste0("p = ", round(pval, 3)))
  return(sprintf("EDF: %.2f | %s", edf, p_text))
}

# Create a label data frame for the plot
text_x_position <- max(df_long$Age, na.rm = TRUE) * 0.75 # Adjust to move text left/right

p_labels <- data.frame(
  Condition = factor(c("Movie", "Rest", "SMT"), levels = levels(df_long$Condition)),
  x_pos = c(text_x_position, text_x_position, text_x_position),
  # Adjust these y_pos values up or down if the text overlaps your lines!
  y_pos = c(0.38, 0.30, 0.26), 
  label = c(get_stats("Movie"), get_stats("Rest"), get_stats("SMT"))
)

# =========================================================================
# 6. Generate Predicted Values
# =========================================================================

# Create a grid of simulated data representing all 3 conditions across the lifespan
dummy_data <- expand.grid(
  Age = seq(min(df_long$Age, na.rm = TRUE), max(df_long$Age, na.rm = TRUE), length.out = 200),
  Condition = factor(c("Movie", "Rest", "SMT"), levels = levels(df_long$Condition)),
  Sex = df_long$Sex[1], # Hold Sex constant
  Subject_ID = df_long$Subject_ID[1] # Placeholder
)

# Hold BOLD constant at its global average to isolate the Age effect
dummy_data$BOLD <- mean(df_long$BOLD, na.rm = TRUE)

# Predict values excluding the random subject effect (Population level)
preds <- predict(m2, newdata = dummy_data, type = "response", se.fit = TRUE, exclude = "s(Subject_ID)")

dummy_data$predicted_vDFC <- preds$fit
dummy_data$upper_CI <- preds$fit + (1.96 * preds$se.fit)
dummy_data$lower_CI <- preds$fit - (1.96 * preds$se.fit)

# =========================================================================
# 7. Build and Save the Dark-Themed Plot
# =========================================================================

age_interaction_plot_dark <- ggplot(dummy_data, aes(x = Age, y = predicted_vDFC, color = Condition, fill = Condition)) +
  
  # Lines and Ribbons
  geom_line(linewidth = 1.2) +
  geom_ribbon(aes(ymin = lower_CI, ymax = upper_CI), alpha = 0.2, color = NA) +
  
  # Add Statistical Labels dynamically linked to their colors
  geom_text(
    data = p_labels, 
    aes(x = x_pos, y = y_pos, label = label, color = Condition), 
    inherit.aes = FALSE,
    fontface = "bold", size = 4.5, hjust = 0, show.legend = FALSE
  ) +
  
  # Labels and Colors
  labs(
    title = "Predicted vDFC Trajectories by Age across different tasks",
    subtitle = "vDFC ~ s(Age|Condition) + s(BOLD|Condition) + Condition + Gender + RE",
    x = "Age (Years)",
    y = "Predicted vDFC",
    color = "Condition",
    fill = "Condition"
  ) +
  scale_color_manual(values = c("Movie" = "#E69F00", "Rest" = "#56B4E9", "SMT" = "#009E73")) +
  scale_fill_manual(values = c("Movie" = "#E69F00", "Rest" = "#56B4E9", "SMT" = "#009E73")) +
  
  # Dark Theme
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

# Display Plot
print(age_interaction_plot_dark)

# Save Plot
ggsave(
  filename = "Predicted vDFC Trajectories by Age across different tasks.png", 
  plot = age_interaction_plot_dark, 
  width = 10, 
  height = 6, 
  dpi = 300, 
  bg = "black"
)