# Quick Reference: With vs. Without Motion Parameters

---

## **Files You Now Have**

| Purpose | Language | File | Use When |
|---------|----------|------|----------|
| **Full analysis** | R | `vdfc_lme_analysis.R` | Motion data available |
| **Full analysis** | MATLAB | `vdfc_lme_analysis.m` | Motion data available |
| **Simplified (no motion)** | R | `vdfc_lme_analysis_NO_MOTION.R` | No motion data |
| **Simplified (no motion)** | MATLAB | `vdfc_lme_analysis_NO_MOTION.m` | No motion data |
| **Documentation** | Markdown | `ANALYSIS_DOCUMENTATION.md` | Understanding the model |
| **This guide** | Markdown | `ALTERNATIVES_NO_MOTION.md` | Detailed alternative approaches |
| **Quick start** | Markdown | `QUICK_START_GUIDE.md` | Getting started |

---

## **Decision Table**

### **Do you have framewise displacement data?**

```
YES → Use: vdfc_lme_analysis.R (or .m)
      ✓ Most scientifically rigorous
      ✓ Standard approach in neuroimaging
      ✓ Results comparable to other studies

NO  → Use: vdfc_lme_analysis_NO_MOTION.R (or .m)
      ⚠ Still valid but report as limitation
      ⚠ Results might have motion confound
      ✓ Can be validated later with motion data
```

---

## **Model Comparison**

### **WITH Motion Parameter (Full Model)**

```r
primary_model <- lmer(
  V_dFC_mean ~ 
    age_z + mental_state + window_size +
    age_z:mental_state + age_z:window_size + mental_state:window_size +
    age_z:mental_state:window_size +
    sex + framewise_displacement +  # ← Motion control
    (mental_state | subject_id) + (age_z | subject_id),
  data = df,
  REML = TRUE
)
```

**Pros:**
- Controls for confounding motion
- Age effect isolated from motion
- Residual variance smaller (cleaner)
- Effect sizes more trustworthy
- Comparable to published studies

**Cons:**
- More parameters (convergence issues possible)
- Requires motion data collection

---

### **WITHOUT Motion Parameter (Simplified Model)**

```r
primary_model <- lmer(
  V_dFC_mean ~ 
    age_z + mental_state + window_size +
    age_z:mental_state + age_z:window_size + mental_state:window_size +
    age_z:mental_state:window_size +
    sex +  # ← No motion control
    (mental_state | subject_id) + (age_z | subject_id),
  data = df,
  REML = TRUE
)
```

**Pros:**
- Simpler model
- Easier convergence
- Works without motion data
- Fewer parameters

**Cons:**
- Cannot statistically control motion
- Age effects may include motion confound
- Effect sizes potentially inflated/deflated
- Results may not replicate with motion control

---

## **Expected Differences in Output**

### **Scenario 1: Age Negatively Correlates with Motion**
(Older people = more natural movement)

```
WITH motion control:
  age effect on V_dFC: β = -0.0005, p = 0.015 (significant)
  
WITHOUT motion control:
  age effect on V_dFC: β = -0.0012, p = 0.001 (larger & more significant)
  
Why? Effects are confounded. Older adults have more motion 
     which increases noise, making V_dFC appear lower.
```

### **Scenario 2: Motion Doesn't Correlate with Age**

```
WITH motion control:
  age effect: β = -0.0007, p = 0.012
  
WITHOUT motion control:
  age effect: β = -0.0006, p = 0.014
  
Why? Minimal difference because age-motion correlation is weak.
```

### **Scenario 3: Motion Correlates with Mental State**
(e.g., more movement during rest)

```
WITH motion control:
  state effect: β_task = +0.0045, p = 0.0001
  age×state interaction: β = 0.0001, p = 0.35 (n.s.)
  
WITHOUT motion control:
  state effect: β_task = +0.0062, p < 0.0001
  age×state interaction: β = 0.00025, p = 0.08 (nearly sig!)
  
Why? State differences partially reflect motion, not true effect.
     Interaction appears larger because residual variance includes motion.
```

---

## **How to Check If Motion Would Matter for Your Data**

### **Quick Compatibility Check (Do You Have Motion Data?)**

```r
# Check if you have motion data
if ("framewise_displacement" %in% names(df)) {
  cat("✓ Motion data available - use full model\n")
} else {
  cat("✗ No motion data - use simplified model\n")
}
```

### **Quick Risk Assessment (Do You Need Motion Control?)**

```r
# Check age-motion correlation (if you have FD)
df_summary <- df %>%
  group_by(subject_id) %>%
  summarise(
    age = mean(age),
    FD = mean(framewise_displacement),
    V_dFC = mean(V_dFC_mean)
  )

# Correlation strength
cor_age_motion <- cor(df_summary$age, df_summary$FD)

if (abs(cor_age_motion) < 0.2) {
  cat("✓ Low age-motion correlation - risk is low\n")
  cat(sprintf("  Correlation: r = %.3f\n", cor_age_motion))
} else if (abs(cor_age_motion) < 0.4) {
  cat("⚠ Moderate age-motion correlation - risk is moderate\n")
  cat(sprintf("  Correlation: r = %.3f\n", cor_age_motion))
} else {
  cat("✗ High age-motion correlation - risk is HIGH\n")
  cat(sprintf("  Correlation: r = %.3f\n", cor_age_motion))
  cat("  → Use motion control if possible!\n")
}
```

---

## **What Changes in the Script?**

### **One Line Difference!**

**Model specification line (around line 60):**

```r
# WITH motion (original)
primary_model <- lmer(
  V_dFC_mean ~ 
    age_z + mental_state + window_size +
    age_z:mental_state + age_z:window_size + mental_state:window_size +
    age_z:mental_state:window_size +
    sex + framewise_displacement +  # ← THIS LINE
    (mental_state | subject_id) + (age_z | subject_id),
  ...
)

# WITHOUT motion (simplified)
primary_model <- lmer(
  V_dFC_mean ~ 
    age_z + mental_state + window_size +
    age_z:mental_state + age_z:window_size + mental_state:window_size +
    age_z:mental_state:window_size +
    sex +  # ← JUST REMOVED THAT LINE
    (mental_state | subject_id) + (age_z | subject_id),
  ...
)
```

---

## **Output File Names**

Files are labeled to help you keep track:

```
WITH motion:
  - fixed_effects_results.csv
  - parcellated_analysis_results.csv
  - effect_sizes.csv

WITHOUT motion:
  - fixed_effects_results_NO_MOTION.csv
  - parcellated_analysis_results_NO_MOTION.csv
  - effect_sizes_NO_MOTION.csv
```

---

## **How to Report Your Approach**

### **If You Use Motion Control (WITH)**

```
Methods:
"The linear mixed-effects model included framewise displacement 
(mean FD) as a nuisance covariate to account for individual 
differences in head motion during scanning..."

Results:
"All effects remained statistically significant after 
controlling for motion (p < 0.05)."
```

### **If You Cannot Use Motion Control (WITHOUT)**

```
Methods:
"Motion parameters were not available for the current analysis. 
All data underwent standard preprocessing including ICA-AROMA 
denoising to mitigate motion artifacts (fMRIPrep v20.x.x)."

Limitations:
"A potential limitation is the absence of explicit motion covariates 
in the statistical model. While preprocessing included motion 
mitigation strategies, individual differences in head motion could 
influence results. Future studies should include motion parameters 
to assess the robustness of these findings."
```

---

## **Transition Path: No Data → Have Data**

If you start WITHOUT motion and later obtain it:

```r
# 1. Run initial analysis without motion
source("vdfc_lme_analysis_NO_MOTION.R")
# Generates: results_NO_MOTION.csv

# 2. Switch to full analysis when data available
source("vdfc_lme_analysis.R")
# Generates: results.csv

# 3. Compare results
results_no_motion <- read.csv("fixed_effects_results_NO_MOTION.csv")
results_with_motion <- read.csv("fixed_effects_results.csv")

# Check if directions/magnitudes are similar
comparison <- results_no_motion %>%
  left_join(results_with_motion, by = "Effect") %>%
  mutate(
    direction_match = sign(Estimate.x) == sign(Estimate.y),
    estimate_diff = abs(Estimate.x - Estimate.y),
    p_direction_match = ifelse(p_holm.x < 0.05, p_holm.y < 0.05, TRUE)
  )

print(comparison)
```

---

## **Bottom Line Summary**

| Aspect | With Motion | Without Motion |
|--------|------------|----------------|
| **Use when** | Motion data available | No motion data |
| **Bias risk** | Low | Medium-High |
| **Convergence** | May need optimization | Usually fine |
| **Power** | Higher (less residual error) | Lower (more noise) |
| **Publication** | Preferred | Acceptable with caveats |
| **Reproducibility** | Higher | Lower |
| **Effort** | Get motion data first! | Just use simplified script |

---

## **Quick Checklist**

Before choosing a script:

```
□ Do you have framewise displacement data?
  → YES: Use vdfc_lme_analysis.R
  → NO: Use vdfc_lme_analysis_NO_MOTION.R

□ Is your data from:
  → REST data primarily: Motion control less critical
  → TASK data: Motion control important (tasks often vary motion)
  → MIXED: Motion control always helpful

□ Sample characteristics:
  → Mostly young adults: Age-motion correlation likely weak
  → Wide age range: Age-motion correlation possibly strong
    (→ motion control more important)

□ What to emphasize in your paper:
  → With motion: "Robust to motion confounds"
  → Without motion: "Validated with preprocessing denoising"
```

---

**Still unsure? Go with the simplified NO_MOTION version and plan to rerun with motion data later if it becomes available.**
