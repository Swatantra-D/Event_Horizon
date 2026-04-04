# Linear Mixed-Effects Model Analysis Documentation
## V_dFC Analysis with Variance Decomposition (Geerligs et al. 2015)

---

## Overview

This analysis implements a comprehensive linear mixed-effects model to examine how dynamic functional connectivity (V_dFC) varies across:
- **Age** (main effect + interactions)
- **Mental state** (rest vs. task conditions)  
- **Window size** (for dynamic connectivity calculation)
- **Covariates**: Sex and mean framewise displacement

The analysis also decomposes V_dFC variance into:
1. **Between-state variance** (state-dependent component)
2. **Trait-like variance** (age-related stability across states)

---

## Model Specification

### Fixed Effects

```
V_dFC_mean ~ age + mental_state + window_size + 
             age × mental_state + 
             age × window_size + 
             mental_state × window_size + 
             age × mental_state × window_size + 
             sex + framewise_displacement
```

### Random Effects

```
(mental_state | subject_id)  = Random slopes for mental state per subject + random intercept
(age | subject_id)           = Random slopes for age per subject
```

**Interpretation**: Random effects account for subject-specific variations in how mental state and age affect V_dFC.

### Reference Levels

- **Mental State**: Rest (reference = rest)
- **Window Size**: Short (reference = short)
- Sex and framewise displacement are nuisance covariates

### Degrees of Freedom

- **Method**: Satterthwaite approximation (recommended)
- Provides more accurate p-values than Kenward-Roger for unbalanced designs

---

## Data Format Requirements

### CSV Input Format

Your data file should contain the following columns:

| Column | Type | Description |
|--------|------|-------------|
| `subject_id` | string/int | Unique subject identifier |
| `age` | numeric | Age in years (will be z-scored) |
| `sex` | binary/factor | 0/1, M/F, or similar coding |
| `mental_state` | string | Must include: "rest", "task1", "task2" (or similar task labels) |
| `window_size` | string | Must include: "short", "medium", "long", "xlarge" |
| `V_dFC_mean` | numeric | Main dependent variable (mean V_dFC across window) |
| `framewise_displacement` | numeric | Mean FD per subject (motion covariate) |
| `roi_id` | int | ROI index (1-90 for AAL atlas) |
| `V_dFC_contrib` | numeric | V_dFC contribution per region (mean absolute difference in connectivity) |

### Example Data Structure

```
subject_id, age, sex, mental_state, window_size, V_dFC_mean, framewise_displacement, roi_id, V_dFC_contrib
S001, 25, M, rest, short, 0.045, 0.12, 1, 0.038
S001, 25, M, rest, medium, 0.052, 0.12, 1, 0.045
S001, 25, M, task1, short, 0.048, 0.12, 1, 0.041
...
S090, 72, F, task2, xlarge, 0.042, 0.15, 90, 0.039
```

---

## Variance Decomposition (Geerligs et al. 2015)

### 1. Between-State Variance Component

Extracted from the **state × subject interaction term** in the random effects:

```
Var(state-specific subject intercepts)
```

Interpretation: How much does V_dFC vary across different mental states for each subject?

### 2. Trait-Like Variance Component

Extracted from the **grand-mean V_dFC** (collapsed across all mental states):

```
Var(mean(V_dFC) across states per subject)
Correlation with age: r(V_dFC_grand_mean, age)
```

Interpretation: Stable V_dFC characteristics that (1) are consistent across tasks and (2) relate to age.

### 3. Partial Eta-Squared

Effect size for each component:

$$\eta_p^2 = \frac{SS_{effect}}{SS_{effect} + SS_{error}}$$

- **Small effect**: 0.01
- **Medium effect**: 0.06
- **Large effect**: 0.14

---

## Statistical Corrections

### Holm-Bonferroni Method (Fixed Effects)

For each fixed effect test:

1. Sort p-values in ascending order
2. Adjust α threshold: $\alpha_i = \alpha / (m - i + 1)$, where i is the rank
3. More powerful than standard Bonferroni while controlling family-wise error rate

### False Discovery Rate (FDR) - Benjamini-Hochberg (Parcellated Analysis)

For 90 ROI tests:

1. Sort p-values: $p_1 \leq p_2 \leq ... \leq p_m$
2. Find largest i where $p_i \leq (i/m) \alpha$
3. Reject all $H_1, ..., H_i$

**Advantage**: Less conservative than Bonferroni; better for exploratory regional analysis

---

## Output Files Generated

### 1. `fixed_effects_results.csv`

**Columns:**
- `Effect`: Name of fixed effect (main effects and interactions)
- `Estimate`: Regression coefficient
- `SE`: Standard error
- `df`: Degrees of freedom (Satterthwaite)
- `t_value`: t-statistic
- `p_value`: Uncorrected p-value
- `p_holm`: Holm-Bonferroni corrected p-value
- `significant`: TRUE/FALSE (p_holm < 0.05)

**Interpretation**: 
- Positive Estimate = higher V_dFC with increase in predictor
- Negative Estimate = lower V_dFC with increase in predictor
- Interactions indicate age effect differs by mental state or window size

### 2. `effect_sizes.csv`

**Columns:**
- `Effect`: Effect of interest
- `Partial_Eta_Sq`: Partial eta-squared (effect size)

**Interpretation**: 
- Effect size not dependent on sample size
- Compare across effects to identify most important drivers of V_dFC

### 3. `parcellated_analysis_results.csv`

**Columns:**
- `roi_id`: AAL region (1-90)
- `roi_name`: Region name (if available)
- `age_z_estimate`: Age effect in this ROI
- `age_z_p_value`: Uncorrected p-value
- `age_z_p_holm`: Holm-Bonferroni corrected (if primary analysis)
- `p_fdr`: False Discovery Rate corrected p-value
- `significant_fdr`: TRUE if p_fdr < 0.05
- `effect_size_age`: Partial eta-squared for age effect

**Interpretation**:
- Shows which brain regions significantly modulate V_dFC with age
- FDR correction appropriate for exploratory regional analysis

---

## Key Model Assumptions

1. **Linearity**: V_dFC changes linearly with age (after relaxation, can add polynomial terms)
2. **Homogeneity of Variance**: Residual variance constant across groups (test with Levene's test)
3. **Normality**: Residuals approximately normally distributed (check with Q-Q plot)
4. **Independence**: Observations independent except for known random effects structure
5. **Random Effects Normality**: Random intercepts/slopes approximately normal

### Diagnostic Checks (to add to your analysis):

```
# Visual diagnostics
plot(model)
qqnorm(residuals(model))

# Formal tests
shapiro.test(residuals(model))  # Normality test
```

---

## Implementation Differences: R vs. MATLAB

| Feature | R (lme4 + lmerTest) | MATLAB (fitlme) |
|---------|-------------------|-----------------|
| Satterthwaite DF | ✓ Full support | ✓ Full support |
| Kenward-Roger DF | ✓ lmerTest | ✗ Limited |
| Three-way interactions | ✓ Full support | ⚠ May have convergence issues |
| Random slope/intercept covariance | ✓ Flexible | ⚠ More limited |
| Model simplification tools | ✓ anova(), drop1() | ⚠ Manual |
| Visualization | ✓ ggplot2 | ✓ Basic graphics |
| **Recommendation** | **Preferred** | Secondary |

---

## Running the Analysis

### R Version

```r
# Set working directory
setwd("C:/Codes/Event_Horizon/Work")

# Source the script
source("vdfc_lme_analysis.R")

# The script will:
# 1. Load required libraries
# 2. Fit the primary model
# 3. Extract variance components
# 4. Apply corrections
# 5. Run parcellated analysis
# 6. Generate plots
# 7. Export results
```

### MATLAB Version

```matlab
% Set working directory
cd C:\Codes\Event_Horizon\Work

% Run the script
vdfc_lme_analysis

% Note: Requires Statistics and Machine Learning Toolbox
% Some features (particularly Satterthwaite DF) have better
% implementation in R for this type of analysis
```

---

## Troubleshooting

### Model Convergence Issues

**Problem**: `Model failed to converge`

**Solutions**:
1. Simplify random effects: Remove random slopes for non-significant predictors
2. Scale predictors: Ensure all continuous variables are centered/scaled
3. Check data: Remove or impute missing values appropriately
4. In R: Use `allFit()` to try different optimizers

### Singular Fit Warning

**Problem**: `boundary (singular) fit: see help('isSingular')`

**Meaning**: Random effect variance estimates near zero

**Solutions**:
1. Remove the singular random effect
2. Use simpler random effects structure
3. Increase sample size if possible

### Missing Data Issues

**Problem**: Different N across analyses due to missing values

**Solutions**:
1. Use `na.omit()` before fitting to ensure consistent sample
2. Use multiple imputation for missing data
3. Document sample sizes for each analysis

---

## Citation Recommendations

When publishing this analysis, cite:

**For Linear Mixed Models:**
- Bates, D., Mächler, M., Bolker, B., & Walker, S. (2015). Fitting linear mixed-effects models using lme4. *Journal of Statistical Software*, 67(1), 1-48.

**For Satterthwaite DF:**
- Kuznetsova, A., Brockhoff, P. B., & Christensen, R. H. B. (2017). lmerTest package: Tests in linear mixed effects models. *Journal of Statistical Software*, 82(13), 1-26.

**For Variance Decomposition:**
- Geerligs, L., Cam-CAN collaboration, & Henson, R. N. (2015). Functional connectivity and structural covariance between the default mode network and the medial temporal lobe. *NeuroImage*, 124, 550-560.

**For Multiple Comparisons:**
- Holm, S. (1979). A simple sequentially rejective multiple test procedure. *Scandinavian Journal of Statistics*, 6, 65-70.
- Benjamini, Y., & Hochberg, Y. (1995). Controlling the false discovery rate: A practical and powerful approach to multiple testing. *Journal of the Royal Statistical Society*, 57, 289-300.

---

## Additional Notes

- **Age Effect Interpretation**: z-scored age coefficient indicates change in V_dFC per SD increase in age (~15-20 years depending on sample)
- **Interaction Interpretation**: Age×State interaction indicates age-related differences in state-dependent V_dFC changes
- **Window Size**: Larger windows capture slower dynamics; smaller windows capture faster dynamics
- **V_dFC**: Variability in FC across time; relates to task engagement and cognitive flexibility

---

## Contact & Support

For questions about this model:
1. Check diagnostic plots for assumption violations
2. Review raw data distribution
3. Consider domain-specific literature for interpretation
4. Test model robustness with simplified versions
