# ==============================================================================
# OBJECTIVE: Generate GAMM predicted plots for multiple structural connectivity
#            metrics across the lifespan.
# ==============================================================================

# 1. Initialization & Dependencies
library(dplyr)
library(tidyr)
library(mgcv)
library(ggplot2)
library(patchwork)

# Set working directory and read data
setwd("/media/cbdl-pratika/CBDL/Pratika/vDFC analysis")
df_wide <- read.csv("vDFC_SC_BOLD_Merged_632.csv")

# 2. Fit Generalized Additive Models (GAMs)
m1 <- gam(Mean_All_SC          ~ s(Age) + Sex, data = df_wide)
m2 <- gam(Network_Density      ~ s(Age) + Sex, data = df_wide)
m3 <- gam(Global_Node_Strength ~ s(Age) + Sex, data = df_wide)


# 3. Unified Visualization Configuration
# Define a single target for dark mode theme parameters
dark_theme <- theme_minimal(base_size = 12) +
  theme(
    plot.background   = element_rect(fill = "#0B0C10", color = NA),
    panel.background  = element_rect(fill = "#0B0C10", color = NA),
    text              = element_text(color = "#FFFFFF"),
    plot.title        = element_text(face = "bold", size = 13, hjust = 0.5, margin = margin(b = 12)),
    axis.title        = element_text(face = "bold", color = "#CCCCCC"),
    axis.text         = element_text(color = "#AAAAAA"),
    panel.grid.major  = element_line(color = "#22252A", linewidth = 0.4),
    panel.grid.minor  = element_line(color = "#15171A", linewidth = 0.2),
    plot.margin       = margin(15, 15, 15, 15)
  )

# Create an evenly spaced sequence for population-level predictions
age_grid <- seq(min(df_wide$Age, na.rm = TRUE), max(df_wide$Age, na.rm = TRUE), length.out = 200)
dummy_data <- data.frame(Age = age_grid, Sex = df_wide$Sex[1])

# Scalable metadata framework grouping models, display titles, and aesthetic colors
model_configs <- list(
  list(model = m1, title = "Global Average SC",            color = "#00FFFF"),
  list(model = m2, title = "Global Network Density",        color = "#FF00FF"),
  list(model = m3, title = "Global Node Strength",   color = "#FFD700")
)


# 4. Functional Execution Pipeline (Predicting & Plotting)
plots_list <- lapply(model_configs, function(cfg) {
  
  # A. Dynamic Statistical Annotation Harvesting
  m_summary <- summary(cfg$model)
  edf       <- m_summary$s.table["s(Age)", "edf"]
  pval      <- m_summary$s.table["s(Age)", "p-value"]
  p_text    <- ifelse(pval < 0.001, "p < 0.001 ***", sprintf("p = %.3f", pval))
  stat_lbl  <- sprintf("EDF = %.2f\n%s", edf, p_text)
  
  # B. Population Prediction Engine with 95% Confidence Intervals
  predictions <- predict(cfg$model, newdata = dummy_data, se.fit = TRUE)
  df_plot <- dummy_data %>% 
    mutate(
      Fit   = predictions$fit,
      Lower = predictions$fit - (1.96 * predictions$se.fit),
      Upper = predictions$fit + (1.96 * predictions$se.fit)
    )
  
  # C. Standardized ggplot Structure Assembly
  ggplot(df_plot, aes(x = Age, y = Fit)) +
    geom_ribbon(aes(ymin = Lower, ymax = Upper), fill = cfg$color, alpha = 0.15) +
    geom_line(color = cfg$color, linewidth = 1.2) +
    annotate(
      "text", x = max(df_plot$Age) * 0.98, y = max(df_plot$Upper), 
      label = stat_lbl, color = cfg$color, fontface = "bold", hjust = 1, vjust = 1, size = 3.8
    ) +
    labs(title = cfg$title, x = "Age (Years)", y = "Predicted Score") +
    dark_theme
})


# 5. Global Assembly & Figure Compilation
final_figure <- wrap_plots(plots_list, ncol = 3) +
  plot_annotation(
    title    = "Structural Connectivity (SC) Lifespan Trajectories",
    subtitle = "SC ~ s(Age) + Gender",
    theme    = theme(
      plot.background = element_rect(fill = "#0B0C10", color = NA),
      plot.title      = element_text(face = "bold", size = 16, color = "#FFFFFF", hjust = 0.5, margin = margin(t = 12, b = 4)),
      plot.subtitle   = element_text(size = 11, color = "#888888", hjust = 0.5, margin = margin(b = 10))
    )
  )

# Display layout interactively
print(final_figure)
 
# Save high-resolution, boundary-safe file
ggsave(
  filename = "SC_Lifespan_Trajectories_Dark_Plots.png", 
  plot     = final_figure, 
  width    = 16, height = 5.5, dpi = 300, bg = "#0B0C10"
)
