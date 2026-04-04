# Alternative Analysis Approaches Without Movement Parameters

---

## **Quick Answer: YES, You Can Run Without Movement Data**

Simply remove `framewise_displacement` from the model. The analysis will still work, but you need to understand the implications.

---

## **Three Scenarios**

### **Scenario 1: No Motion Data at All**

Use the simplified script: `vdfc_lme_analysis_NO_MOTION.R`

```r
# Remove this line entirely:
sex + framewise_displacement +

# Replace with:
sex +
```

**Trade-offs:**
- ✓ Simpler model
- ✓ Fewer parameters to estimate
- ✓ Lower convergence issues
- ✗ Cannot statistically control for motion artifacts
- ✗ Age effects might include motion confound

---

### **Scenario 2: Motion Data Available BUT at Subject Level Only**

If you have **one motion value per subject** (averaged across all scans):

```r
# df structure:
# subject_id | age | sex | mean_FD | V_dFC_mean | ...

primary_model <- lmer(
  V_dFC_mean ~ 
    age_z + mental_state + window_size +
    age_z:mental_state + age_z:window_size + mental_state:window_size +
    age_z:mental_state:window_size +
    sex + mean_FD +  # Subject-level motion
    (mental_state | subject_id) + (age_z | subject_id),
  data = df,
  REML = TRUE
)
```

**Advantages:**
- Controls for individual differences in head motion
- Still accounts for age-motion correlation
- Simpler than scan-level correction
- Less convergence issues

**Tip:** Compute subject-level FD as:
```r
df_motion <- df %>%
  group_by(subject_id) %>%
  summarise(mean_FD = mean(framewise_displacement, na.rm = TRUE))

df <- df %>% left_join(df_motion)
```

---

### **Scenario 3: Different Quality Metrics Available**

If you have other acquisition quality measures:

```r
primary_model <- lmer(
  V_dFC_mean ~ 
    age_z + mental_state + window_size +
    # ... interactions ...
    sex + 
    temporal_SNR +           # Signal quality
    # OR
    scan_duration +          # More data = better
    # OR
    signal_to_noise_ratio +  # Registration quality
    (mental_state | subject_id) + (age_z | subject_id),
  data = df,
  REML = TRUE
)
```

---

## **Implications of Running WITHOUT Motion Correction**

### **1. Potential Bias in Age Effect**

```
Real scenario:
- Older adults have slightly more head motion
- This motion inflates V_dFC estimates (more noise)
- You might see: Age → Lower V_dFC
  But this could be: Age → More Motion → More Noise → Appears lower

Risk level: MEDIUM
  - If age-motion correlation is weak: minimal bias
  - If age-motion correlation is strong: moderate bias
```

### **2. Mental State × Age Interaction Issues**

```
If tasks require different amounts of movement:
- Rest: Less movement
- Task: More movement

You might find:
- Age effect differs by mental state
- But this could be due to motion, not true state differences

Risk level: MEDIUM-HIGH
  - Very sensitive to motion artifacts
  - FMRIPrep or similar denoising helps partially
```

### **3. Effect Size Inflation/Deflation**

```
Without motion control:
- Residual error (σ²ₑ) includes motion noise
- Other effects appear smaller (larger denominator)
- Or inflated if motion correlates with effect

Your effect sizes might not be comparable to:
- Published studies (with motion control)
- Your own follow-up studies (with motion control)

Risk level: LOW-MEDIUM
  - Effect directions usually remain consistent
  - Magnitudes less reliable
```

---

## **How to Assess the Risk**

### **If You Have Motion Data Later**

Conduct a **sensitivity analysis**:

```r
# Model 1: No motion control
model_no_motion <- lmer(
  V_dFC_mean ~ age_z + mental_state + window_size + ... ,
  data = df
)

# Model 2: With motion control
model_with_motion <- lmer(
  V_dFC_mean ~ age_z + mental_state + window_size + ... + framewise_displacement,
  data = df
)

# Compare results
summary(model_no_motion)
summary(model_with_motion)

# If estimates are similar → Safe
# If estimates change substantially → Results were confounded
```

### **Visual Check**

```r
# Plot age effect against motion (if you have FD data)
df_summary <- df %>%
  group_by(subject_id, age, framewise_displacement) %>%
  summarise(V_dFC_mean = mean(V_dFC_mean), .groups = 'drop')

ggplot(df_summary, aes(x = age, y = framewise_displacement)) +
  geom_point() +
  geom_smooth(method = "lm") +
  labs(title = "Does Age Correlate with Motion?")

# Correlation
cor.test(df_summary$age, df_summary$framewise_displacement)
```

If age-motion correlation is **r < 0.2** → Low risk
If age-motion correlation is **r > 0.4** → Higher risk

---

## **What to Report in Your Manuscript**

### **Honest Reporting (No Motion Data)**

```markdown
## Methods

The primary model did not include head motion parameters as 
nuisance covariates, as these data were not available for the 
current analysis. However, all included scans underwent standard 
preprocessing (reference: fMRIPrep v20.X.X) which included 
ICA-AROMA denoising to attenuate motion artifacts.

## Limitations

A potential limitation of the present analysis is the absence 
of explicit motion covariates. While preprocessing included 
motion mitigation strategies, individual differences in head 
motion could influence results. Future studies should include 
motion parameters to assess the robustness of these findings.
```

---

## **Alternatives to Motion Parameters**

### **1. Use Preprocessing Robustness**

```
Good preprocessing helps:
✓ ICA-AROMA denoising (reduces motion artifacts)
✓ fMRIPrep (standard alignment, distortion correction)
✓ Motion regression during preprocessing
✓ High-pass filtering (removes low-frequency motion)

Caveat: Doesn't perfectly eliminate motion effects
```

### **2. Change the Outcome Variable**

Instead of raw V_dFC, use **residualized** outcome:

```r
# Pre-residualize V_dFC against motion
df_residualized <- df %>%
  group_by(subject_id) %>%
  mutate(
    V_dFC_residual = residuals(lm(V_dFC_mean ~ framewise_displacement))
  ) %>%
  ungroup()

# Then model without motion
primary_model <- lmer(
  V_dFC_residual ~  # Use residuals
    age_z + mental_state + window_size + ... ,
  data = df_residualized
)
```

**Advantage:** Removes motion effects upfront
**Disadvantage:** Loses motion variation that might be real

### **3. Exclude High-Motion Subjects**

```r
# If you have motion data
df_clean <- df %>%
  filter(framewise_displacement < mean(framewise_displacement) + 1.5*sd(framewise_displacement))

# Then run analysis on clean sample
# Report: "N subjects excluded for excessive motion: X"
```

---

## **Recommended Approach (In Order of Preference)**

### **Best → Worst**

1. **✓✓✓ Get Motion Data & Include It**
   - Most scientifically sound
   - Typical for published research
   - Provides transparency

2. **✓✓ Subject-Level Motion Control**
   - Still controls for individual differences
   - Adequate if scan-level FD unavailable
   - Easy to implement

3. **✓ Quality Preprocessing + Acknowledge Limitation**
   - Run without covariate
   - Report as limitation in methods
   - Conduct sensitivity check later if possible
   - Be honest about uncertainty

4. **⚠ Residualize Against Motion (if available)**
   - Works but less standard
   - Reduces interpretability
   - Use if motion is major confounder

5. **✗ Exclude High-Motion Subjects**
   - Biases sample
   - Reduces statistical power
   - Creates artificial sample
   - Only use with strong justification

---

## **Updated Script Comparison**

I've provided **two versions**:

### **Original Script: `vdfc_lme_analysis.R`**
- Includes framewise_displacement
- Most robust
- Use if you have motion data

### **Simplified Script: `vdfc_lme_analysis_NO_MOTION.R`**
- Removes motion covariate
- Adds warnings about implications
- Use if no motion data available

---

## **Key Differences in Output**

| Aspect | With Motion | Without Motion |
|--------|------------|----------------|
| **Model complexity** | More parameters | Simpler |
| **DF approximation** | More complex | Simpler |
| **Confidence in age effect** | Higher | Moderate |
| **Residual error** | Smaller (cleaner) | Larger (includes motion) |
| **Effect sizes** | Adjusted for motion | Not adjusted |
| **Comparability** | Better with other studies | Harder to compare |
| **Convergence issues** | Possible | Less likely |

---

## **Summary Decision Tree**

```
Do you have framewise displacement data?
│
├─ YES → Use original script: vdfc_lme_analysis.R
│        Most robust, standard approach
│
└─ NO  → Do you have ANY motion measure?
         │
         ├─ YES (subject-level) → Modify original script:
         │                        Add subject-level FD average
         │
         └─ NO → Use simplified script: vdfc_lme_analysis_NO_MOTION.R
                 Then:
                 1. Report as limitation
                 2. Conduct sensitivity check if FD becomes available
                 3. Consider quality preprocessing documentation
```

---

## **Example: How to Modify Either Script**

### **To Switch Between Versions:**

**Original → Simplified (Remove motion):**
```r
# Line to remove:
sex + framewise_displacement +

# Replace with:
sex +
```

**Simplified → Original (Add motion):**
```r
# Add after 'sex +' :
sex + framewise_displacement +
```

Both scripts will work correctly with this single change.

---

## **Questions to Ask About Your Data**

Before deciding which approach:

1. **Do you have ANY motion data?**
   - If yes, use it!

2. **Is your fMRI preprocessing standard?**
   - If yes to ICA-AROMA, fMRIPrep → helps somewhat

3. **Are older subjects more prone to motion?**
   - Quick correlation check
   - If yes → motion control even more important

4. **Are you comparing groups?**
   - If yes → motion control crucial
   - If exploring age trends → moderate importance

---

## **Bottom Line**

**You CAN run without motion parameters**, but:
- ✓ Do it if data unavailable
- ✗ Don't prefer it if motion data exists
- ⚠ Report honestly in your methods
- ✓ Plan sensitivity analyses for future
