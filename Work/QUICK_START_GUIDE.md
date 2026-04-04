# Quick-Start Guide: Data Preparation & Running the Analysis

## Step 1: Prepare Your Data

### Data Structure Checklist

Before running the analysis, ensure your data contains:

```
□ subject_id          - Unique identifier per subject
□ age                 - Age in years (numeric)
□ sex                 - Binary (0/1, M/F, or 1/2)
□ mental_state        - Factor (rest, task1, task2, etc.)
□ window_size         - Factor (short, medium, long, xlarge)
□ V_dFC_mean          - Primary outcome variable
□ framewise_displacement - Motion covariate (numeric)
□ roi_id              - ROI identifier (1-90 for AAL atlas)
□ V_dFC_contrib       - V_dFC contribution per region
```

### Example: Converting from MAT to CSV (MATLAB)

```matlab
% Load your .mat file
load('your_data.mat');  % Assuming variable 'dataTable'

% Ensure proper variable types
dataTable.subject_id = categorical(dataTable.subject_id);
dataTable.mental_state = categorical(dataTable.mental_state);
dataTable.window_size = categorical(dataTable.window_size);
dataTable.sex = categorical(dataTable.sex);
dataTable.roi_id = categorical(dataTable.roi_id);

% Check data
head(dataTable)
size(dataTable)

% Export to CSV
writetable(dataTable, 'vdfc_analysis_data.csv');
```

### Example: Creating Sample Data in R

```r
# Create a sample dataset with proper structure
set.seed(42)

sample_data <- expand.grid(
  subject_id = paste0("S", 1:50),
  mental_state = c("rest", "task1", "task2"),
  window_size = c("short", "medium", "long", "xlarge"),
  roi_id = 1:90
) %>%
  mutate(
    # Add subject-level attributes (same across rows for each subject)
    age = rep(sample(20:80, 50, replace = TRUE), each = 3*4*90),
    sex = rep(sample(c("M", "F"), 50, replace = TRUE), each = 3*4*90),
    framewise_displacement = rep(runif(50, 0.05, 0.20), each = 3*4*90),
    
    # Add outcome variables with some structure
    V_dFC_mean = 0.050 + 
                 0.0001 * age +                    # Small age effect
                 ifelse(mental_state == "task1", 0.003, 
                        ifelse(mental_state == "task2", 0.001, 0)) +
                 ifelse(window_size == "medium", 0.002,
                        ifelse(window_size == "long", 0.001, 0)) +
                 rnorm(n(), mean = 0, sd = 0.005),  # Random noise
    
    V_dFC_contrib = 0.040 + 
                    0.00008 * age + 
                    rnorm(n(), mean = 0, sd = 0.003)
  ) %>%
  select(subject_id, age, sex, mental_state, window_size, 
         V_dFC_mean, framewise_displacement, roi_id, V_dFC_contrib)

# Save as CSV
write.csv(sample_data, "vdfc_analysis_data.csv", row.names = FALSE)

# View structure
head(sample_data)
summary(sample_data)
```

---

## Step 2: Identify Your Data in the Current Workspace

Based on your Event_Horizon folder, look for:

1. **Main data files:**
   - `Event_Horizon/Work/` - Check for existing data tables
   - `Event_Horizon/Leida/` - LEiDA results
   - `Event_Horizon/codeforproject2/` - Processed data files

2. **Loading from MATLAB files:**

```matlab
% If your data is in a .mat file:
load('LEiDA_results.mat');
% or
load('path_to_your_data.mat');

% Find variable names
who

% Examine structure
head(dataVariable)
```

3. **Loading from CSV:**

```r
# In R:
data <- read.csv("path/to/your/data.csv")

# In MATLAB:
data = readtable("path/to/your/data.csv");
```

---

## Step 3: Running the Analysis in R (Recommended)

### 3a. Install Required Packages (First Time Only)

```r
install.packages(c("lme4", "lmerTest", "car", "tidyverse", "ggplot2"))

# Verify installation
library(lme4)
library(lmerTest)
library(car)
library(tidyverse)
library(ggplot2)
```

### 3b. Run the Analysis Script

```r
# Set your working directory
setwd("C:/Codes/Event_Horizon/Work")

# Load your prepared data
df <- read.csv("vdfc_analysis_data.csv")

# Run the analysis script
source("vdfc_lme_analysis.R")

# The script will automatically:
# - Prepare data (z-score age, create factors)
# - Fit the primary LME model
# - Extract variance components
# - Apply corrections
# - Fit 90 regional models
# - Generate results tables and plots
# - Save CSV output files
```

### 3c. Check Results

```r
# View fixed effects
fixed_effects_results <- read.csv("fixed_effects_results.csv")
print(fixed_effects_results)

# View regional results
parcellated_results <- read.csv("parcellated_analysis_results.csv")
print(head(parcellated_results[parcellated_results$significant_fdr, ]))

# View effect sizes
effect_sizes <- read.csv("effect_sizes.csv")
print(effect_sizes)
```

---

## Step 4: Running the Analysis in MATLAB (Alternative)

### 4a. Check Required Toolbox

```matlab
% Verify Statistics and Machine Learning Toolbox is installed
ver statistics_toolbox
```

### 4b. Load Data

```matlab
% Set working directory
cd C:\Codes\Event_Horizon\Work

% Load data from CSV
dataTable = readtable("vdfc_analysis_data.csv");

% Or from MAT file
load("LEiDA_results.mat");

% Check data
head(dataTable)
height(dataTable)
```

### 4c. Run Script

```matlab
% Run the analysis
vdfc_lme_analysis

% Important: Make sure dataTable is defined in workspace first!
% The script expects 'dataTable' variable to exist
```

---

## Step 5: Interpret Results

### Key Statistics to Examine

**From `fixed_effects_results.csv`:**

```
Effect                 | Estimate | p_holm | Interpretation
-----------------------|----------|--------|-------------------
age_z                  | 0.0005   | 0.042  | Age significantly predicts V_dFC
mental_state: task1    | 0.0032   | <0.001 | Task1 shows higher V_dFC than rest
window_size: medium    | 0.0015   | 0.018  | Medium windows show higher V_dFC
age_z:mental_state     | 0.0001   | 0.156  | Age effect doesn't differ by state
```

**From `parcellated_analysis_results.csv`:**

- **Significant regions**: Those with `significant_fdr = TRUE`
- **Effect magnitude**: `age_z_estimate` - direction and strength
- **Effect size**: `effect_size_age` - practical significance

**From generated figures:**

1. **Age trends by condition**: Slopes indicate age-related V_dFC changes
2. **Regional results**: Which brain regions show age-dependent effects

---

## Step 6: Troubleshooting

### Problem: "No variable named 'X'"

**Solution**: Check column names match exactly:
```r
# View column names
names(df)

# Rename if needed
df <- df %>% rename(correct_name = wrong_name)
```

### Problem: "Factor levels not specified"

**Solution**: Ensure categorical variables have correct levels:
```r
# Check levels
levels(df$mental_state)

# Set reference level
df$mental_state <- factor(df$mental_state, 
                          levels = c("rest", "task1", "task2"))
```

### Problem: "Model failed to converge"

**Solution**: Simplify random effects structure:
```r
# Try simpler model (random intercepts only)
simple_model <- lmer(
  V_dFC_mean ~ age_z + mental_state + window_size +
    age_z:mental_state + age_z:window_size + mental_state:window_size +
    age_z:mental_state:window_size +
    sex + framewise_displacement +
    (1 | subject_id),  # Random intercepts only
  data = df,
  REML = TRUE
)
```

### Problem: "NaN or Inf in p-values"

**Solution**: Check for missing/infinite values:
```r
# Identify problematic rows
df[!complete.cases(df), ]

# Remove missing data
df_clean <- na.omit(df)

# Recenter variables
df$V_dFC_mean <- df$V_dFC_mean - mean(df$V_dFC_mean, na.rm = TRUE)
```

---

## Step 7: Customization

### Changing the Model

Edit the model formula in the script:

```r
# Original model
primary_model <- lmer(
  V_dFC_mean ~ 
    age_z + mental_state + window_size +
    age_z:mental_state + age_z:window_size + mental_state:window_size +
    age_z:mental_state:window_size +
    sex + framewise_displacement +
    (mental_state | subject_id) + (age_z | subject_id),
  data = df
)

# Alternative: Simpler model (no 3-way interaction)
simplified_model <- lmer(
  V_dFC_mean ~ 
    age_z + mental_state + window_size +
    age_z:mental_state + age_z:window_size + mental_state:window_size +
    sex + framewise_displacement +
    (mental_state | subject_id) + (age_z | subject_id),
  data = df
)

# Alternative: More complex (polynomial age)
poly_model <- lmer(
  V_dFC_mean ~ 
    poly(age_z, 2) + mental_state + window_size +
    poly(age_z, 2):mental_state +
    sex + framewise_displacement +
    (mental_state | subject_id),
  data = df
)
```

### Changing the Correction Method

```r
# Hochberg instead of Holm (more liberal)
p_hochberg <- p.adjust(p_values, method = "hochberg")

# Benjamini-Hochberg FDR
p_bh <- p.adjust(p_values, method = "BH")

# No correction
p_uncorrected <- p_values
```

### Filtering Results

```r
# Only significant effects
sig_effects <- fixed_effects %>% 
  filter(p_holm < 0.05) %>%
  arrange(p_holm)

# Only large effects
large_effects <- effect_sizes %>%
  filter(Partial_Eta_Sq > 0.06)

# Regional results in specific networks
roi_network_mapping <- data.frame(
  roi_id = 1:90,
  network = c("DMN", "DMN", ..., "Sensory", "Sensory")  # Your mapping
)

dmn_results <- roi_results %>%
  left_join(roi_network_mapping) %>%
  filter(network == "DMN", significant_fdr)
```

---

## Step 8: Generate Publication Figures

```r
# Detailed manuscript figure
p_main <- ggplot(df, aes(x = age, y = V_dFC_mean, color = mental_state)) +
  geom_point(alpha = 0.4, size = 2) +
  geom_smooth(method = "lm", se = TRUE, alpha = 0.2, size = 1) +
  facet_wrap(~window_size, labeller = labeller(
    window_size = c(short = "Short Window", 
                    medium = "Medium Window",
                    long = "Long Window",
                    xlarge = "Extra-Long Window")
  )) +
  theme_minimal(base_size = 12) +
  scale_color_viridis_d(name = "Mental State", 
                        labels = c(rest = "Rest", task1 = "Task 1", task2 = "Task 2")) +
  labs(x = "Age (years)", 
       y = "V_dFC (mean)",
       title = "Effect of Age and Mental State on V_dFC") +
  theme(legend.position = "bottom",
        panel.border = element_rect(color = "black", fill = NA))

ggsave("figure_age_effect.pdf", p_main, width = 10, height = 8, dpi = 300)

# Regional effects figure
p_regional <- ggplot(parcellated_results, 
                     aes(x = roi_id, y = -log10(p_fdr), fill = significant_fdr)) +
  geom_col() +
  geom_hline(yintercept = -log10(0.05), linetype = "dashed", color = "red") +
  scale_fill_manual(values = c("FALSE" = "lightgray", "TRUE" = "darkred")) +
  theme_minimal(base_size = 12) +
  labs(x = "AAL Region", 
       y = "-log10(FDR-corrected p-value)",
       title = "Age Effect Across 90 AAL Regions",
       fill = "Significant (FDR < 0.05)") +
  theme(legend.position = "bottom")

ggsave("figure_regional_effects.pdf", p_regional, width = 12, height = 5, dpi = 300)
```

---

## Final Checklist

Before submitting your manuscript:

```
□ Data structure verified (correct columns, no missing values)
□ Age z-scored (verify: mean ≈ 0, SD ≈ 1)
□ Reference levels correct (rest = reference, short = reference)
□ Model converges without warnings
□ p-values reasonable (not all significant, not all non-significant)
□ Fixed effects table complete with Holm-Bonferroni corrections
□ Variance decomposition components reported
□ Parcellated results show FDR-corrected p-values
□ Effect sizes (partial eta-squared) reported
□ Figures publication-ready
□ Results match model formula in text
□ Sample size and missing data documented
□ All output files saved and backed up
```

---

## Contact

For specific issues with your data:
1. Post sample data structure (first 5 rows)
2. Show error message exactly as printed
3. Report R or MATLAB version
4. List package versions: `sessionInfo()` (R) or `ver` (MATLAB)
