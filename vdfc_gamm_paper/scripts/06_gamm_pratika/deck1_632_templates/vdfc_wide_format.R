
# Objective : Convert vdfc long format file to wide format for easy readability 

# Load necessary libraries
# If you don't have these installed, run: install.packages(c("dplyr", "tidyr", "readr"))
library(dplyr)
library(tidyr)
library(readr)

# 1. Set your working directory (update this if your file is saved elsewhere)
setwd("/media/cbdl-pratika/CBDL/Pratika/vDFC analysis")

# 2. Read the long format dataset
long_data <- read_csv("vdfc_central_tendency_all_data_120830032026.csv")

# 3. Convert to wide format
wide_data <- long_data %>%
  pivot_wider(
    # The columns that define the new column categories
    names_from = c(condition, window), 
    
    # The actual numerical values that will populate these new columns
    values_from = c(vdfc_mean, vdfc_median, vdfc_sd),
    
    # Connects the names with an underscore (e.g., "vdfc_mean_rest_Short")
    names_sep = "_" 
  )

# 4. Save the new wide dataset to a CSV for your downstream GAMM analysis
write_csv(wide_data, "vdfc_central_tendency_wide_format.csv")