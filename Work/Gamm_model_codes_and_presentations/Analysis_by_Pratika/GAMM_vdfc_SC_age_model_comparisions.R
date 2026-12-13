# ==============================================================================
# OBJECTIVE: Does SC explain variations in vDFC beyond age? 
#            GAMM model comparisions
# ==============================================================================

# =========================================================================
# 1. LOAD REQUIRED LIBRARIES
# =========================================================================
library(dplyr)
library(tidyr)
library(mgcv)
library(ggplot2)
library(gratia)
library(emmeans)

# =========================================================================
# 2. DATA PREPARATION
# =========================================================================
setwd("/media/cbdl-pratika/CBDL/Pratika/vDFC analysis")
df_wide <- read.csv("vDFC_SC_BOLD_Merged_632.csv")

df_long <- df_wide %>%
  rename(
    vDFC_Rest   = vdfc_mean_rest_short,
    vDFC_Movie  = vdfc_mean_movie_short,
    vDFC_SMT    = vdfc_mean_smt_short,
    BOLD_Rest   = Average_Amplitude_Rest,
    BOLD_Movie  = Average_Amplitude_Movie,
    BOLD_SMT    = Average_Amplitude_SMT
  ) %>%
  pivot_longer(
    cols      = matches("vDFC_|BOLD_"),
    names_to  = c(".value", "Condition"),
    names_sep = "_"
  ) %>%
  mutate(
    Subject_ID = as.factor(Subject_ID),
    Condition  = as.factor(Condition),
    Sex        = as.factor(Sex) 
  )

# =========================================================================
# 3. FIT GENERALIZED ADDITIVE MIXED MODELS (GAMMs)
# =========================================================================

# --- Model 1: Baseline Reference Model ---
m1 <- bam(
  vDFC ~ Condition + Sex + 
    s(Age, by = Condition, k = 10) + 
    s(BOLD, by = Condition, k = 10) + 
    s(Subject_ID, bs = "re"),
  data   = df_long,
  method = "ML"
)

# --- Define Structural Network Variables for Models 2, 3, and 4 ---
sc_metrics <- c("Mean_All_SC", "Network_Density", "Global_Node_Strength")

# Automatically generate and fit the structural models using lapply
sc_models <- lapply(sc_metrics, function(metric) {
  # Construct formula programmatically
  form <- as.formula(sprintf(
    "vDFC ~ Condition + Sex + s(%s, k = 10) + s(Age, by = Condition, k = 10) + s(BOLD, by = Condition, k = 10) + s(Subject_ID, bs = 're')", 
    metric
  ))
  
  message(sprintf("Fitting GAMM containing: %s...", metric))
  bam(form, data = df_long, method = "ML")
})

# Assign identifiable names to list entries
names(sc_models) <- c("m2", "m3", "m4")
m2 <- sc_models[["m2"]]
m3 <- sc_models[["m3"]]
m4 <- sc_models[["m4"]]

# =========================================================================
# 4. STATISTICAL MODEL COMPARISON OUTPUTS
# =========================================================================
cat("\n--- Model Summaries ---\n")
summary(m1); summary(m2); summary(m3); summary(m4)

cat("\n--- Formal ANOVA Model Comparisons (Likelihood Ratio Tests) ---\n")
print(anova(m1, m2, test = "Chisq"))
print(anova(m1, m3, test = "Chisq"))
print(anova(m1, m4, test = "Chisq"))

cat("\n--- Raw AIC Comparison ---\n")
print(AIC(m1, m2))
print(AIC(m1, m3))
print(AIC(m1, m4))

# =========================================================================
# 5. PRESENTATION-READY VISUALIZATION (DARK THEME)
# =========================================================================

# --- Create the Summary Dataset ---
aic_data <- data.frame(
  Model           = c("Baseline (No SC)", "Mean All SC", "Global Node Strength", "Network Density"),
  AIC_Value       = c(-10059.40, -10059.87, -10059.87, -10060.69),
  P_Smooth        = c(NA, 0.036, 0.036, 0.000824),
  P_Anova         = c(NA, 0.08055, 0.08055, 0.1282)
)

# --- Calculate Delta AIC and Multi-line Layout Text Labels ---
aic_data <- aic_data %>%
  mutate(
    Delta_AIC = AIC_Value - AIC_Value[1],
    Model     = factor(Model, levels = c("Baseline (No SC)", "Mean All SC", "Global Node Strength", "Network Density")),
    Label     = case_when(
      Model == "Baseline (No SC)" ~ "Baseline Model\n(Reference)",
      TRUE ~ sprintf("\u0394 AIC: %.2f\np(smooth) = %s\np(ANOVA) = %.3f", 
                     Delta_AIC, 
                     ifelse(P_Smooth < 0.001, "< 0.001", sprintf("%.3f", P_Smooth)), 
                     P_Anova)
    )
  )

# --- Generate the High-Impact Dark Theme Bar Chart ---
aic_plot <- ggplot(aic_data, aes(x = Model, y = Delta_AIC, fill = Model)) +
  geom_bar(stat = "identity", width = 0.6, color = "white", linewidth = 0.5) +
  # Dynamically anchors text slightly beneath each bar's edge
  geom_text(
    aes(y = Delta_AIC - 0.05, label = Label), 
    vjust      = 1, 
    color      = "white", 
    size       = 4.5, 
    fontface   = "bold", 
    lineheight = 1.2
  ) +
  # Custom Palette: Dark Reference, High-contrast Blue, Winning Teal Highlight
  scale_fill_manual(values = c("#333333", "#4A90E2", "#4A90E2", "#50E3C2")) + 
  # Safe padding expansion for multi-line x-axis text blocks
  scale_y_continuous(limits = c(min(aic_data$Delta_AIC) - 1.0, 0.1)) + 
  labs(
    title    = "Model Fit Comparison (\u0394 AIC) & Significance",
    subtitle = "Lower AIC values indicate a better fitting model. Network Density provides the optimal balance of information.",
    y        = "\u0394 AIC (Relative to Baseline)",
    x        = ""
  ) +
  theme_minimal() +
  theme(
    plot.background   = element_rect(fill = "#0B0C10", color = NA),
    panel.background  = element_rect(fill = "#0B0C10", color = NA),
    panel.grid.major  = element_line(color = "#1F2833", linewidth = 0.5),
    panel.grid.minor  = element_blank(),
    text              = element_text(color = "white"),
    axis.text         = element_text(color = "white", size = 12),
    axis.text.x       = element_text(angle = 0, size = 13, face = "bold"),
    axis.title        = element_text(color = "white", size = 14, face = "bold"),
    plot.title        = element_text(color = "white", size = 18, face = "bold"),
    plot.subtitle     = element_text(color = "#C5C6C7", size = 12),
    legend.position   = "none"
  )

print(aic_plot)

# --- Save Plot Vector Artifact ---
ggsave(
  filename = "GAMM_vDFC_SC_Model_Comparison_Dark.png", 
  plot     = aic_plot, 
  width    = 10, 
  height   = 7, 
  dpi      = 300, 
  bg       = "#0B0C10"
)

