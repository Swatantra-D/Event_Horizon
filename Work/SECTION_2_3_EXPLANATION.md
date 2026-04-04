# MATLAB LME Analysis: Sections 2 & 3 Explained

## SECTION 2: PRIMARY LINEAR MIXED-EFFECTS MODEL (WITHOUT MOTION)

### What This Section Does
Fits a comprehensive linear mixed-effects model to understand how V_dFC (voxelwise dynamic functional connectivity) varies with age, mental state, and window size. The model accounts for multiple sources of variability and their interactions.

---

### 2.1 The Model Formula

```matlab
formula = 'V_dFC_mean ~ age_z + mental_state + window_size + ' + ...
          'age_z:mental_state + age_z:window_size + mental_state:window_size + ' + ...
          'age_z:mental_state:window_size + sex';
```

#### Breakdown of Formula Terms:

**Left side:** `V_dFC_mean`
- **Dependent variable**: The outcome we're trying to predict/explain
- Represents mean V_dFC for a given observation

**Fixed Effects (Right side):**

| Term | Type | Meaning |
|------|------|---------|
| `age_z` | Main effect | Base age effect on V_dFC (z-scored for standardization) |
| `mental_state` | Main effect | Effect of behavioral context (rest, task, movie, etc.) |
| `window_size` | Main effect | Effect of temporal window duration (short, medium, long) |
| `age_z:mental_state` | 2-way interaction | Does age affect V_dFC differently in each state? |
| `age_z:window_size` | 2-way interaction | Does age affect V_dFC differently for different window sizes? |
| `mental_state:window_size` | 2-way interaction | Does mental state effect depend on window size? |
| `age_z:mental_state:window_size` | 3-way interaction | Joint effect of all three factors |
| `sex` | Covariate | Control for biological sex differences |

#### Mathematical Formulation:

$$V_{\text{dFC}_{ij}} = \beta_0 + \beta_1 \text{age}_{z,ij} + \beta_2 \text{state}_{ij} + \beta_3 \text{window}_{ij} + \beta_4 \text{age}_z \times \text{state}_{ij} + \beta_5 \text{age}_z \times \text{window}_{ij} + \beta_6 \text{state} \times \text{window}_{ij} + \beta_7 \text{age}_z \times \text{state} \times \text{window}_{ij} + \beta_8 \text{sex}_{ij} + b_{0i} + b_{\text{state},i} + b_{\text{age},i} + \epsilon_{ij}$$

Where:
- $\beta$ terms = fixed effects (population-level)
- $b_i$ terms = random effects (subject-specific deviations)
- $\epsilon_{ij}$ = residual error
- Subscript $i$ = subject
- Subscript $j$ = observation within subject

---

### 2.2 Random Effects Structure

```matlab
'RandomSpec', '1 + mental_state + age_z | subject_id'
```

#### What This Means:

**Format:** `random_formula | grouping_variable`

The model allows three random effects **per subject**:

| Random Component | Interpretation |
|------------------|-----------------|
| `1` | **Random Intercept**: Each subject has a different baseline V_dFC |
| `mental_state` | **Random slope for state**: How state affects V_dFC varies by subject |
| `age_z` | **Random slope for age**: Age effect strength differs across subjects |

#### Mathematical Representation:

For subject $i$:
- $b_{0i} \sim N(0, \sigma_b^2)$ = random intercept variance
- $b_{\text{state},i} \sim N(0, \sigma_{\text{state}}^2)$ = random slope variance for state
- $b_{\text{age},i} \sim N(0, \sigma_{\text{age}}^2)$ = random slope variance for age

**Why include these random effects?**

1. **Random intercepts**: Subjects differ in their overall V_dFC levels (trait-like property)
2. **Random slopes for state**: Some subjects show stronger state effects than others
3. **Random slopes for age**: Age affects V_dFC more in some people than others (state-dependent aging)

---

### 2.3 Model Fitting Options

```matlab
lme_model = fitlme(dataTable, formula, ...
    'RandomSpec', '1 + mental_state + age_z | subject_id', ...
    'FitMethod', 'REML', ...
    'DummyVarCoding', 'full');
```

#### Key Parameters:

**`FitMethod`, 'REML'**
- **REML** = Restricted Maximum Likelihood
- Used for comparing nested models with different random structures
- Conservative estimates of fixed effects
- (Alternative: 'ML' for maximum likelihood, used when comparing different fixed effects)

**`DummyVarCoding`, 'full'**
- How to handle categorical variables (mental_state, window_size)
- 'full' = all categories get separate coefficients (full rank design matrix)
- (Alternative: 'reference' would use one category as baseline)

---

### 2.4 Model Output

The code displays:

```matlab
disp(lme_model);           % Full model summary
disp(fe_table);            % Just the fixed effects coefficients table
```

#### Expected Output Structure:

**Fixed Effects Table contains:**
- `Name`: Coefficient name (e.g., "age_z", "mental_state:movie", "(Intercept)")
- `Estimate`: Coefficient value (effect size)
- `SE`: Standard error
- `tStat`: t-statistic = Estimate / SE
- `pValue`: Statistical significance
- `Lower / Upper`: 95% confidence interval

#### Example Interpretation:

If you see: `age_z | -0.0028 | p = 0.001`
- Age has a -0.0028 effect on V_dFC per standard deviation of age
- This is statistically significant (p < 0.05)
- Older subjects show lower V_dFC

---

## SECTION 3: VARIANCE DECOMPOSITION

### What This Section Does
Breaks down the total variance in V_dFC into meaningful components:
- **State-dependent variance**: How much V_dFC varies due to mental state
- **Trait-like variance**: Individual differences in baseline V_dFC
- **Age-trait relationship**: Does trait V_dFC correlate with age?

---

### 3.1 Extract Random Effects

```matlab
RE = randomEffects(lme_model);

if size(RE, 2) > 1
    state_slopes = RE(:, 2:end);
    state_variance = var(mean(state_slopes, 2, 'omitnan'));
else
    state_variance = 0;
end
```

#### What `randomEffects()` Returns:

**Matrix structure** (subjects × random effect components):

| Subject | Intercept (b₀) | State slope (b_state) | Age slope (b_age) |
|---------|----------------|-----------------------|-------------------|
| 001 | 0.0145 | 0.0087 | -0.0012 |
| 002 | -0.0032 | 0.0156 | 0.0008 |
| 003 | 0.0089 | -0.0064 | -0.0019 |
| ... | ... | ... | ... |

#### Calculation Explanation:

```matlab
state_slopes = RE(:, 2:end);  
% Extracts columns 2 and beyond (skip intercept column)
% Result: Nx2 matrix of [state_slope, age_slope] for each subject

state_variance = var(mean(state_slopes, 2, 'omitnan'));
% mean(..., 2) = average the slopes across columns for each row
%                → Average random slope per subject
% var(...) = variance of these averages across subjects
%            → How much individual slopes differ
```

#### Interpretation:

- **High state_variance**: People differ substantially in how mental state affects their V_dFC
  - Some people strongly modulate V_dFC by state
  - Others show minimal state effects
  
- **Low state_variance**: Mental state affects V_dFC similarly across people

---

### 3.2 Calculate Trait-like Properties (Subject Averages)

```matlab
% Grand-mean V_dFC per subject
grand_mean_vdfc = varfun(@mean, dataTable, 'GroupingVariables', 'subject_id', ...
    'InputVariables', 'V_dFC_mean');

% Subject-level age
age_per_subject = varfun(@mean, dataTable, 'GroupingVariables', 'subject_id', ...
    'InputVariables', 'age');
```

#### What This Does:

**Aggregates down to subject level** (gets one value per subject):

```
Original: 
  Subject 001: [V_dFC=0.25, V_dFC=0.27, V_dFC=0.24, V_dFC=0.26] (4 obs)
  Subject 002: [V_dFC=0.31, V_dFC=0.29] (2 obs)

After aggregation:
  Subject 001: mean_V_dFC = 0.255, age = 45
  Subject 002: mean_V_dFC = 0.300, age = 67
```

#### Why Do This?

- Creates **subject-level summary statistics**
- Removes state and window-specific variation
- Captures the **trait-like** (between-subject) properties
- Allows calculation of correlation between V_dFC and age

---

### 3.3 Calculate Trait-Age Correlation

```matlab
[trait_age_corr, p_corr] = corr(grand_mean_vdfc.mean_V_dFC_mean, ...
                                 age_per_subject.mean_age);
```

#### What This Measures:

**Pearson correlation** between:
- X-axis: Average V_dFC per subject (trait-like V_dFC)
- Y-axis: Age per subject

#### Mathematical Formula:

$$r = \frac{\sum_{i=1}^{n} (V_{\text{dFC}_i} - \overline{V_{\text{dFC}}}) (age_i - \overline{age})}{\sqrt{\sum_{i=1}^{n} (V_{\text{dFC}_i} - \overline{V_{\text{dFC}}})^2} \sqrt{\sum_{i=1}^{n} (age_i - \overline{age})^2}}$$

#### Output Returns:

- `trait_age_corr` = correlation coefficient (-1 to +1)
- `p_corr` = p-value for significance test

#### Interpretation Examples:

| r | p-value | Meaning |
|---|---------|---------|
| -0.35 | 0.002 | **Significant negative**: Older subjects have lower trait V_dFC |
| +0.12 | 0.45 | **Not significant**: No clear age-trait relationship |
| -0.62 | <0.001 | **Strong negative**: Age strongly predicts baseline V_dFC |

**Biological Interpretation:**
- Negative correlation → "trait aging effect": people decline with age
- Positive correlation → age-related compensation
- No correlation → individual recruitment strategies vary

---

### 3.4 Calculate Trait Variance

```matlab
trait_variance = var(grand_mean_vdfc.mean_V_dFC_mean);
```

#### What This Measures:

**Between-subject variance** in averaged V_dFC

$$\sigma_{\text{trait}}^2 = \frac{1}{n-1} \sum_{i=1}^{n} (\overline{V_{\text{dFC}}_i} - \overline{V_{\text{dFC}}})^2$$

Where $\overline{V_{\text{dFC}}_i}$ = average V_dFC for subject $i$

#### Interpretation:

- **High trait_variance** (e.g., 0.015): 
  - Large individual differences in baseline V_dFC
  - Suggests strong trait/age effects
  - Good opportunity for biomarker development
  
- **Low trait_variance** (e.g., 0.002):
  - Similar V_dFC across subjects
  - States or windows more important than traits
  - Less clear biological stratification

---

### 3.5 Variance Decomposition Summary Table

The section prints a summary:

```
Between-state variance: 0.003450
Trait-like variance: 0.008920
Correlation (trait with age): r = -0.347, p = 0.0012
```

#### How to Interpret Together:

| Statistic | Value | Interpretation |
|-----------|-------|-----------------|
| state_variance | 0.00345 | Mental state accounts for ~26% of total variation |
| trait_variance | 0.00892 | Individual differences account for ~69% of variation |
| trait_age_corr | -0.347 (p=0.001) | **Age explains ~12% of trait variance** (r²=0.12) |

#### Practical Meaning:

> "While individual differences in V_dFC are substantial (~69% of variance), aging is a significant driver: older subjects have systematically lower V_dFC across states, explaining 12% of between-subject variation."

---

## Summary: Sections 2 & 3 Together

### The Complete Story:

**Section 2 answers:** 
✓ What factors affect V_dFC?
✓ How strong are these effects?
✓ Do factors interact?

**Section 3 answers:**
✓ How much variation comes from individual differences vs. states?
✓ Is V_dFC trait-like (stable across situations)?
✓ Does the trait component relate to age?

### The Flow:

```
Section 2: FIT MODEL
    ↓
    Estimates all effects and their strengths
    
Section 3: INTERPRET VARIANCES
    ↓
    Quantifies sources of variation
    ↓
    Asks: Are we looking at traits or states?
    
Combined insight:
    Model answers "what" (which factors matter)
    Variance decomposition answers "how much" (relative importance)
```

---

## Key Differences from Python Analysis

| Feature | Python (earlier) | MATLAB (Section 2-3) |
|---------|------------------|----------------------|
| Interaction structure | State × Age | State × Age × Window + Sex covariate |
| Random effects | Random intercept only | Random intercept + 2 slopes |
| Motion correction | Included in formula | Explicitly excluded |
| Variance analysis | ICC and slopes | Random effects extraction + correlation |
| Output | Predictions + plots | Fixed effects + between-subject variance |

