
# Objective: To store required vDFC mean with whole brain average BOLD amplitude
# Note:      Only vDFC mean calculated for short window length is stored in output file
#            because only vdfc_mean_short showed significant decline with age 

library(dplyr)

# 1. Read both CSV files if they aren't already in your workspace
vdfc_wide <- read.csv("vdfc_central_tendency_wide_format.csv")
bold_amp  <- read.csv("Subjects_BOLD_amplitudes.csv")

# 2. Extract the ID column and place it as the first column in the BOLD data frame
bold_amp_updated <- bold_amp %>%
  mutate(
    Subject_ID = vdfc_wide$ID,
    Age = vdfc_wide$age,
    Sex = vdfc_wide$sex,
    vdfc_mean_rest_short  = vdfc_wide$vdfc_mean_rest_Short,
    vdfc_mean_movie_short = vdfc_wide$vdfc_mean_movie_Short,
    vdfc_mean_smt_short   = vdfc_wide$vdfc_mean_smt_Short
       ) %>% 
  select(-Subject) %>%                                
  select(Subject_ID, Age, Sex, vdfc_mean_rest_short, vdfc_mean_movie_short, vdfc_mean_smt_short,everything())        # Relocate 'ID' to be the very first column

# 3. Save the updated data frame back to a CSV file
write.csv(bold_amp_updated, file = "vdfc_mean_short_with_BOLD_amp.csv", row.names = FALSE)