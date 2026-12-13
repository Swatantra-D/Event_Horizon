# =============================================================================
# EXPLORATORY CHECK (not the paper's final analysis; no BOLD-amplitude term)
#
# Question: in the REPROCESSED Glasser (HCP_360) vDFC table, how large is the LINEAR age
# effect on vDFC itself, per task, at each timescale?
#   (1) per-cell Pearson correlations (27 cells), exact zeros dropped;
#   (2) linear mixed models (random intercept per participant, as in the GAMMs) with
#       likelihood-ratio tests for a common linear age effect and for age x task;
#   (3) task-specific linear slopes per decade of age.
# The BOLD-adjusted version needs the co-lead author's amplitude column (not available here):
# see gamm_age_beyond_bold_template.R.
#
# History: a first version also fitted mgcv GAMMs with smooth age (45 fits with ~650 random-effect
# levels); it was stopped after ~20 min because the cost scales steeply with the number of
# participants. Linear effects do not need that machinery, so lme4 is used here.
#
# Input : reprocessed Glasser central-tendency table (same lineage as deck 2; 651 participants)
# =============================================================================
suppressPackageStartupMessages({library(lme4); library(lmerTest); library(dplyr)})
set.seed(42)

path   <- "C:/Datasets/Main/vdfc_variables/vdfc_results/vdFC_clear_run/vdfc_central_tendency_HCP_dswau_2026-08-20_12-12-32.csv"
outdir <- "C:/Codes/Event_Horizon/_audit/drafts/gamm_main_paper/analysis"

d <- read.csv(path, stringsAsFactors = FALSE)
d$condition <- factor(d$condition, levels = c("rest", "movie", "smt"))
d$sex   <- factor(d$sex)
d$ID    <- factor(d$ID)
d$age10 <- d$age / 10                      # slopes are reported per decade
windows  <- c("Short", "Medium", "Long")
measures <- c("mean", "median", "sd")
cat("Rows:", nrow(d), " participants:", nlevels(d$ID), "\n")

# ---------------------------------------------------------------- 1. per-cell Pearson r
cells <- list()
for (w in windows) for (m in measures) for (cn in levels(d$condition)) {
  x <- d %>% filter(window == w, condition == cn)
  v <- x[[paste0("vdfc_", m)]]
  keep <- is.finite(v) & v > 0                      # exact zeros are failed extractions, not data
  ct <- cor.test(x$age[keep], v[keep])
  cells[[length(cells) + 1]] <- data.frame(window = w, measure = m, task = cn, n = sum(keep), n_zero_dropped = sum(!keep),
      r = unname(ct$estimate), ci_lo = ct$conf.int[1], ci_hi = ct$conf.int[2], p = ct$p.value)
}
cells <- bind_rows(cells)
write.csv(cells, file.path(outdir, "results_linear_r_glasser_reprocessed.csv"), row.names = FALSE)
cat("\n=== Pearson r (age vs vDFC); exact zeros dropped ===\n")
print(cells %>% mutate(across(c(r, ci_lo, ci_hi), ~ round(.x, 3)), p = signif(p, 3)), row.names = FALSE)

# ---------------------------------------------------------------- 2. LRTs and 3. slopes
lrt <- list(); sl <- list()
for (w in windows) for (m in measures) {
  dd <- d %>% filter(window == w); dd$y <- dd[[paste0("vdfc_", m)]]; dd <- dd %>% filter(is.finite(y), y > 0)
  m0 <- lmer(y ~ condition + sex + (1 | ID), data = dd, REML = FALSE)
  m1 <- lmer(y ~ condition + sex + age10 + (1 | ID), data = dd, REML = FALSE)
  m2 <- lmer(y ~ condition * age10 + sex + (1 | ID), data = dd, REML = FALSE)
  a1 <- anova(m0, m1); a2 <- anova(m1, m2)
  lrt[[length(lrt) + 1]] <- data.frame(window = w, measure = m, n_rows = nrow(dd), n_participants = nlevels(droplevels(dd$ID)),
      common_linear_age_chisq = a1$Chisq[2], common_linear_age_df = a1$Df[2], common_linear_age_p = a1$`Pr(>Chisq)`[2],
      age_x_task_chisq = a2$Chisq[2], age_x_task_df = a2$Df[2], age_x_task_p = a2$`Pr(>Chisq)`[2])
  g <- lmer(y ~ 0 + condition + condition:age10 + sex + (1 | ID), data = dd)       # REML, Satterthwaite p
  co <- summary(g)$coefficients
  for (cn in levels(d$condition)) {
    nm <- paste0("condition", cn, ":age10")
    sl[[length(sl) + 1]] <- data.frame(window = w, measure = m, task = cn, slope_per_decade = co[nm, "Estimate"],
        se = co[nm, "Std. Error"], p = co[nm, "Pr(>|t|)"])
  }
}
lrt <- bind_rows(lrt); sl <- bind_rows(sl)
write.csv(lrt, file.path(outdir, "results_lmm_lrt_noBOLD_glasser_reprocessed.csv"), row.names = FALSE)
write.csv(sl,  file.path(outdir, "results_task_slopes_noBOLD_glasser_reprocessed.csv"), row.names = FALSE)
cat("\n=== LRT: common linear age effect and age x task (no BOLD) ===\n")
print(lrt %>% mutate(across(where(is.numeric), ~ signif(.x, 3))), row.names = FALSE)
cat("\n=== task-specific linear slopes per decade (no BOLD) ===\n")
print(sl %>% mutate(across(c(slope_per_decade, se, p), ~ signif(.x, 3))), row.names = FALSE)
cat("\nDone.\n")
