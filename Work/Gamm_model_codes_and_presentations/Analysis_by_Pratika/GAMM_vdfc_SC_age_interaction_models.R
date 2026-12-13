# 1. Load Required Libraries
library(dplyr)
library(tidyr)
library(mgcv)
library(ggplot2)
library(gratia)
library(emmeans) # NEW: For testing baseline marginal means

# 2. Data Preparation
setwd("/media/cbdl-pratika/CBDL/Pratika/vDFC analysis")
df_wide <- read.csv("vDFC_SC_BOLD_Merged_632.csv")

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

# Model 1:
m1 <- bam(
  vDFC ~ Condition + Sex + 
    s(Age, by=Condition, k=10) + 
    s(BOLD, by=Condition, k=10) + 
    s(Subject_ID, bs="re"),
  data = df_long,
  method = "ML"
)

# Model 2:
m2 <- bam(
  vDFC ~ Condition + Sex +
    s(Age, by=Condition, k=10) +
    s(Mean_All_SC, k=10) +
    ti(Age, Mean_All_SC,
       by=Condition,
       k=c(10,10)) +
    s(BOLD, by=Condition, k=10) +
    s(Subject_ID, bs="re"),
  data=df_long,
  method="ML"
)

# Model 3:
m3 <- bam(
  vDFC ~ Condition + Sex +
    s(Age, by=Condition, k=10) +
    s(Network_Density, k=10) +
    ti(Age, Network_Density,
       by=Condition,
       k=c(10,10)) +
    s(BOLD, by=Condition, k=10) +
    s(Subject_ID, bs="re"),
  data=df_long,
  method="ML"
)
# =========================================================================
# 4. Statistical Model Comparison 
# =========================================================================

cat("\n--- Model summaries ---\n")
summary(m1)
summary(m2)
summary(m3)


cat("\n--- Formal ANOVA Model Comparison (Likelihood Ratio Test) ---\n")
model_comparison12 <- anova(m1, m2, test="Chisq")
print(model_comparison12)
model_comparison13 <- anova(m1, m3, test="Chisq")
print(model_comparison13)


cat("\n--- AIC Comparison ---\n")
print(AIC(m1, m2))
print(AIC(m1, m3))

