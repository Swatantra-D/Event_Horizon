# =========================================================================
# OBJECTIVE: Test if vDFC decreases with age across the lifespan, 
# strictly controlling for condition-specific average BOLD amplitude.
# =========================================================================

# 1. Load Required Libraries
library(dplyr)
library(tidyr)
library(mgcv)
library(ggplot2)
library(gratia)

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
    # Convert grouping variables to factors for GAMM modeling
    Subject_ID = as.factor(Subject_ID),
    Condition = as.factor(Condition),
    Sex = as.factor(Sex) 
  )

# =========================================================================
# 3. Fit the Generalized Additive Mixed Models (GAMMs)
# =========================================================================

# Model 1: Null Model (Excludes Age)
# Calculates variance explained purely by Condition, BOLD (by Condition), Sex, and Subject
m1 <- bam(
  vDFC ~ Condition + Sex + s(BOLD, by=Condition, k=10) + s(Subject_ID, bs="re"),
  data = df_long,
  method = "ML"
)

# Model 2: Full Model (Includes Age)
# Adds the global non-linear trajectory for Age
m2 <- bam(
  vDFC ~ Condition + Sex + s(Age) + s(BOLD, by=Condition, k=10) + s(Subject_ID, bs="re"),
  data = df_long,
  method = "ML"
)

# =========================================================================
# 4. Statistical Model Comparison (Answering the Hypothesis)
# =========================================================================

# View overall summary of the Full model
cat("\n--- Full Model Summary ---\n")
summary(m2)
summary(m1)

# Compare Null vs Full 
cat("\n--- Likelihood Ratio Test & AIC ---\n")
AIC(m1, m2)
anova(m1, m2, test="Chisq")

# =========================================================================
# Plotting Predicted vDFC Values with Statistical Annotations
# =========================================================================

# 1. Extract the exact statistics from your fitted model (m2)
model_sum <- summary(m2)

# Pull the EDF and p-value specifically for the s(Age) term
age_edf <- model_sum$s.table["s(Age)", "edf"]
age_pval <- model_sum$s.table["s(Age)", "p-value"]

# Format the p-value text so it looks clean (e.g., "p < 0.001" instead of scientific notation)
p_text <- ifelse(age_pval < 0.001, "p < 0.001", paste0("p = ", round(age_pval, 3)))

# Create the final text label you want on the graph
stat_label <- sprintf("s(Age) Statistics:\nEDF = %.2f\n%s", age_edf, p_text)

# 2. Create a "Dummy" Dataframe for Predictions
# To see the pure effect of Age, we simulate a dataset varying Age from min to max,
# while holding BOLD constant at its mean, and fixing Condition and Sex to baselines.
dummy_data <- data.frame(
  Age = seq(min(df_long$Age, na.rm = TRUE), max(df_long$Age, na.rm = TRUE), length.out = 100),
  Condition = factor("Rest", levels = levels(df_long$Condition)), 
  Sex = factor("MALE", levels = levels(df_long$Sex)), # Assumes "MALE" is a level in your data
  BOLD = mean(df_long$BOLD, na.rm = TRUE),
  Subject_ID = df_long$Subject_ID[1] # Placeholder required for prediction, but mathematically ignored below
)

# 3. Generate Predicted Values from the GAMM
# CRITICAL: We use exclude = "s(Subject_ID)" so the prediction gives us the average
# population trajectory, rather than the trajectory of the specific placeholder Subject_ID.
preds <- predict(m2, newdata = dummy_data, exclude = "s(Subject_ID)", se.fit = TRUE)

# Calculate the 95% Confidence Intervals (1.96 * Standard Error)
dummy_data$predicted_vDFC <- preds$fit
dummy_data$upper_CI <- preds$fit + (1.96 * preds$se.fit)
dummy_data$lower_CI <- preds$fit - (1.96 * preds$se.fit)

# 4. Build the Plot with ggplot2
predicted_plot_dark <- ggplot(dummy_data, aes(x = Age, y = predicted_vDFC)) +
  
  # Add the Confidence Interval Ribbon (Neon Cyan with transparency)
  geom_ribbon(aes(ymin = lower_CI, ymax = upper_CI), fill = "#00FFFF", alpha = 0.2) +
  
  # Add the Main Prediction Line (Bright Cyan)
  geom_line(color = "#00FFFF", size = 1.2) +
  
  # Add the Statistical Text Annotation (White text for contrast)
  annotate("text", 
           x = max(dummy_data$Age),            
           y = max(dummy_data$upper_CI) + 0.01, 
           label = stat_label, 
           hjust = 1, vjust = 1,               
           fontface = "bold", size = 4.5, color = "white") +
  
  # Labels
  labs(
    title = "Predicted vDFC trajectory by Age",
    subtitle = "vDFC ~ s(Age) + s(BOLD|Condition) + Condition + Gender + RE",
    x = "Age (Years)",
    y = "Predicted vDFC"
  ) +
  
  # Apply the Dark Theme
  theme_minimal(base_size = 14) +
  theme(
    # Set the main backgrounds to black
    plot.background = element_rect(fill = "black", color = NA),
    panel.background = element_rect(fill = "black", color = NA),
    
    # Change text colors to white/light gray
    text = element_text(color = "white"),
    plot.title = element_text(face = "bold", size = 16, color = "white"),
    plot.subtitle = element_text(color = "gray70", size = 12),
    axis.title = element_text(face = "bold", color = "white"),
    axis.text = element_text(color = "gray80"),
    
    # Grid lines (Subtle dark gray so they don't distract)
    panel.grid.major = element_line(color = "gray20", size = 0.5),
    panel.grid.minor = element_blank()
  )

# Display the plot in the R console
print(predicted_plot_dark)

# =========================================================================
# 2. Save the Plot in High Resolution
# =========================================================================

# Explicitly defining bg = "black" prevents ggsave from adding a white border
ggsave("GAMM_vDFC_vs_age.png", 
       plot = predicted_plot_dark, 
       width = 8, height = 6, dpi = 300, 
       bg = "black")

cat("\nPlot successfully saved as 'GAMM_vDFC_vs_age.png' in your working directory!\n")


