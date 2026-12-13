# ==============================================================================
# OBJECTIVE: To visualize vDFC and SC relationshio across 3 conditions
#            Without GAMM model comparisions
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
# RAW DATA SCATTER: 3-PANEL PLOT (Mean_All_SC, Network_Density, Global_Node_Strength)
# =========================================================================
library(ggplot2)
library(dplyr)
library(tidyr)

# 1. Pivot the data to a "longer" format strictly for the SC variables
# This allows ggplot to automatically facet them into three panels
df_sc_long <- df_long %>%
  pivot_longer(
    cols = c("Mean_All_SC", "Network_Density", "Global_Node_Strength"),
    names_to = "SC_Metric",
    values_to = "SC_Value"
  ) %>%
  # Rename the metric labels to look professional in the panel headers
  mutate(
    SC_Metric = recode_factor(SC_Metric,
                              "Mean_All_SC"          = "Mean All SC",
                              "Network_Density"      = "Network Density",
                              "Global_Node_Strength" = "Global Node Strength"
    )
  )

# 2. Generate the 3-panel plot
sc_raw_3panel <- ggplot(df_sc_long, aes(x = SC_Value, y = vDFC, color = Condition, fill = Condition)) +
  # Add slightly transparent data points
  geom_point(alpha = 0.2, size = 1.5) +
  # Add unadjusted smooth trend lines for each condition
  geom_smooth(method = "gam", formula = y ~ s(x, bs = "cs", k = 10), alpha = 0.2, linewidth = 1.2) +
  # Create the 3 side-by-side panels, allowing the X-axis to scale independently
  facet_wrap(~ SC_Metric, scales = "free_x") +
  # Custom colors
  scale_color_manual(values = c("Rest" = "#4A90E2", "Movie" = "#F5A623", "SMT" = "#50E3C2")) +
  scale_fill_manual(values =  c("Rest" = "#4A90E2", "Movie" = "#F5A623", "SMT" = "#50E3C2")) +
  labs(
    title = "Raw SC-vDFC Relationships Across Cognitive States",
    subtitle = "vDFC ~ s(SC, bs = cs) ",
    x = "Structural Connectivity (SC) Value",
    y = "Dynamic Functional Connectivity (vDFC)"
  ) +
  theme_minimal() +
  theme(
    plot.background   = element_rect(fill = "#0B0C10", color = NA),
    panel.background  = element_rect(fill = "#0B0C10", color = NA),
    panel.grid.major  = element_line(color = "#1F2833", linewidth = 0.5),
    panel.grid.minor  = element_blank(),
    # Style the headers for each panel
    strip.background  = element_rect(fill = "#1F2833", color = NA),
    strip.text        = element_text(color = "white", size = 13, face = "bold"),
    text              = element_text(color = "white"),
    axis.text         = element_text(color = "white", size = 11),
    axis.title        = element_text(color = "white", size = 14, face = "bold"),
    plot.title        = element_text(color = "white", size = 16, face = "bold"),
    plot.subtitle     = element_text(color = "#C5C6C7", size = 12),
    # Move the legend to the bottom to save horizontal space
    legend.position   = "bottom",
    legend.background = element_rect(fill = "#0B0C10", color = NA),
    legend.text       = element_text(color = "white", size = 12),
    legend.title      = element_text(color = "white", face = "bold")
  )

print(sc_raw_3panel)

# Save the plot securely (Notice the width is extended to 14 to accommodate 3 panels cleanly)
ggsave("Raw_SC_vDFC_Dark.png", plot = sc_raw_3panel, width = 14, height = 6, dpi = 300, bg = "#0B0C10")
