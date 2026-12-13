
# Objective: To find out vDFC relation with BOLD Amp across different tasks 

# Load necessary libraries (Adding gratia for advanced GAMM plotting)
library(dplyr)
library(tidyr)
library(mgcv)
library(ggplot2)
library(gratia)

# =========================================================================
# 1. Data Preparation (Your provided code)
# =========================================================================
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
# 1. Fit the Models (Using ML for valid Likelihood Ratio Testing)
# =========================================================================

# Model 0: Null Hypothesis (BOLD affects vDFC the exact same way in all tasks)
m0 <- gam(
  vDFC ~ Condition + Sex + 
    s(BOLD, k = 10) + 
    s(Subject_ID, bs = "re"),
  data = df_long,
  method = "ML"  # MUST BE ML FOR ANOVA COMPARISON
)

# Model 1: Main Hypothesis (BOLD affects vDFC differently depending on the task)
m1 <- gam(
  vDFC ~ Condition + Sex + 
    s(BOLD, by = Condition, k = 10) + 
    s(Subject_ID, bs = "re"),
  data = df_long,
  method = "ML"  # MUST BE ML FOR ANOVA COMPARISON
)
##############################################################################
# Examine Results
##############################################################################
summary(m0)
summary(m1)

##############################################################################
# GAM Diagnostics
##############################################################################

gam.check(m1)

# =========================================================================
# 2. Post-Hoc Analysis: Formal Model Comparison
# =========================================================================

cat("\n--- Formal ANOVA Model Comparison (Likelihood Ratio Test) ---\n")
# We use a Chi-Square test to compare the deviance of the two models
model_comparison <- anova(m0, m1, test = "Chisq")
print(model_comparison)

cat("\n--- AIC (Akaike Information Criterion) Comparison ---\n")
# Lower AIC is better. A difference > 2 is meaningful.
AIC(m0, m1)

# =========================================================================
# 3. Visualize the Winning Model (m1)
# =========================================================================
# (Assuming m1 wins, we visualize the distinct curves)

library(gratia)
library(ggplot2)
library(dplyr)

# Extract smooth estimates using the modern gratia column names
bold_smooths <- smooth_estimates(
  m1, 
  select = c("s(BOLD):ConditionMovie", "s(BOLD):ConditionRest", "s(BOLD):ConditionSMT")
)

# Clean up condition names
bold_smooths <- bold_smooths %>%
  mutate(
    Clean_Condition = case_when(
      .smooth == "s(BOLD):ConditionMovie" ~ "Movie",
      .smooth == "s(BOLD):ConditionRest" ~ "Rest",
      .smooth == "s(BOLD):ConditionSMT" ~ "SMT"
    )
  )

# Plot
# 1. Create the Dark-Themed Plot
bold_interaction_plot_dark <- ggplot(bold_smooths, aes(x = BOLD, y = .estimate, color = Clean_Condition, fill = Clean_Condition)) +
  geom_line(linewidth = 1.2) +
  geom_ribbon(aes(ymin = .estimate - .se, ymax = .estimate + .se), alpha = 0.2, color = NA) +
  labs(
    title = "Significant Factor-Smooth Interaction: BOLD vs vDFC",
    subtitle = "ANOVA confirms independent smooths per condition provide a superior fit",
    x = "Average BOLD Amplitude",
    y = "Partial Effect on vDFC",
    color = "Condition",
    fill = "Condition"
  ) +
  scale_color_manual(values = c("Movie" = "#E69F00", "Rest" = "#56B4E9", "SMT" = "#009E73")) +
  scale_fill_manual(values = c("Movie" = "#E69F00", "Rest" = "#56B4E9", "SMT" = "#009E73")) +
  theme_minimal() +
  theme(
    # --- Background Colors ---
    plot.background = element_rect(fill = "black", color = NA),
    panel.background = element_rect(fill = "black", color = NA),
    legend.background = element_rect(fill = "black", color = NA),
    legend.key = element_rect(fill = "black", color = NA),
    
    # --- Grid Lines ---
    panel.grid.major = element_line(color = "gray30", linewidth = 0.3),
    panel.grid.minor = element_line(color = "gray15", linewidth = 0.2),
    
    # --- Text and Labels (Flipped to White/Light Gray) ---
    text = element_text(color = "white"),
    plot.title = element_text(face = "bold", size = 14, color = "white"),
    plot.subtitle = element_text(color = "gray70"),
    axis.text = element_text(color = "gray80"),
    axis.title = element_text(color = "white"),
    legend.text = element_text(color = "white"),
    legend.title = element_text(color = "white"),
    legend.position = "bottom"
  )

# Display the plot in the viewer
print(bold_interaction_plot_dark)

# =========================================================================
# 2. Save the Plot
# =========================================================================

# Save with a completely Transparent Background 
# (Highly recommended for inserting into PowerPoint or dark-themed posters)
ggsave(
  filename = "BOLD_vDFC_Interaction_Transparent.png", 
  plot = bold_interaction_plot_dark, 
  width = 10, 
  height = 6, 
  dpi = 300, 
  bg = "transparent" # Renders the background invisible so your slide color shows through
)

# =========================================================================
# Plotting Predicted Values (Real-World vDFC Scale)
# =========================================================================

# 1. Create a grid of simulated data to predict on
# We create 200 evenly spaced points of BOLD for each condition.
new_data <- expand.grid(
  BOLD = seq(min(df_long$BOLD, na.rm = TRUE), max(df_long$BOLD, na.rm = TRUE), length.out = 200),
  Condition = factor(c("Movie", "Rest", "SMT"), levels = levels(df_long$Condition)),
  Sex = df_long$Sex[1],             # <--- NEW: Placeholder Sex (required by the model formula)
  Subject_ID = df_long$Subject_ID[1] # Placeholder subject (required by the model formula)
)

# 2. Generate Predicted Values
# We use exclude = "s(Subject_ID)" so the model ignores the placeholder subject 
# and gives us the universal, population-level prediction.
predictions <- predict(m1, newdata = new_data, type = "response", se.fit = TRUE, exclude = "s(Subject_ID)")

# Add the results back into our simulated dataframe
new_data$Predicted_vDFC <- predictions$fit
new_data$SE <- predictions$se.fit

# =========================================================================
# 1. Create a Label Data Frame for the P-Values
# =========================================================================
# We get these values directly from the summary(m1) console output.
# You will likely need to tweak the 'y_pos' numbers slightly depending 
# on the exact final heights of your lines.

# Assuming the maximum BOLD value is around 0.08, we position the text near the right edge (e.g., 0.06).
text_x_position <- max(new_data$BOLD, na.rm = TRUE) * 0.80 

p_labels <- data.frame(
  Condition = factor(c("Movie", "Rest", "SMT"), levels = c("Movie", "Rest", "SMT")),
  x_pos = c(text_x_position, text_x_position, text_x_position),
  
  # Approximate Y-axis positions for the Predicted Plot (adjust these if the text overlaps the lines)
  y_pos = c(0.37, 0.315, 0.285), 
  
  label = c("p = 0.187", "p < 0.001 ***", "p = 0.126")
)

# 3. Create the Dark-Themed Predicted Plot
predicted_plot_dark <- ggplot(new_data, aes(x = BOLD, y = Predicted_vDFC, color = Condition, fill = Condition)) +
  geom_line(linewidth = 1.2) +
  geom_ribbon(aes(ymin = Predicted_vDFC - SE, ymax = Predicted_vDFC + SE), alpha = 0.2, color = NA) +
  
  # ---> ADDED GEOM_TEXT LAYER HERE <---
  geom_text(
    data = p_labels, 
    aes(x = x_pos, y = y_pos, label = label, color = Condition), 
    inherit.aes = FALSE,    # Prevents geom_text from looking for the 'fill' or 'SE' aesthetics
    fontface = "bold", 
    size = 5,               # Size of the text
    hjust = 0,              # Left-aligns the text
    show.legend = FALSE     # Prevents an 'a' from appearing inside your legend boxes
  ) +
  
  labs(
    title = "Predicted vDFC Trajectories by BOLD amplitude across different tasks conditions",
    subtitle = "vDFC ~ Condition + s(BOLD|Condition) + Gender + RE",
    x = "Average BOLD Amplitude",
    y = "Predicted vDFC", # Updated Y-axis label
    color = "Condition",
    fill = "Condition"
  ) +
  scale_color_manual(values = c("Movie" = "#E69F00", "Rest" = "#56B4E9", "SMT" = "#009E73")) +
  scale_fill_manual(values = c("Movie" = "#E69F00", "Rest" = "#56B4E9", "SMT" = "#009E73")) +
  theme_minimal() +
  theme(
    # --- Background Colors ---
    plot.background = element_rect(fill = "black", color = NA),
    panel.background = element_rect(fill = "black", color = NA),
    legend.background = element_rect(fill = "black", color = NA),
    legend.key = element_rect(fill = "black", color = NA),
    
    # --- Grid Lines ---
    panel.grid.major = element_line(color = "gray30", linewidth = 0.3),
    panel.grid.minor = element_line(color = "gray15", linewidth = 0.2),
    
    # --- Text and Labels ---
    text = element_text(color = "white"),
    plot.title = element_text(face = "bold", size = 14, color = "white"),
    plot.subtitle = element_text(color = "gray70"),
    axis.text = element_text(color = "gray80"),
    axis.title = element_text(color = "white"),
    legend.text = element_text(color = "white"),
    legend.title = element_text(color = "white"),
    legend.position = "bottom"
  )

# Display the plot in the viewer
print(predicted_plot_dark)

# =========================================================================
# 4. Save the Predicted Plot
# =========================================================================
ggsave(
  filename = "BOLD_vDFC_Predictions_Transparent.png", 
  plot = predicted_plot_dark, 
  width = 10, 
  height = 6, 
  dpi = 300, 
  bg = "transparent"
)

