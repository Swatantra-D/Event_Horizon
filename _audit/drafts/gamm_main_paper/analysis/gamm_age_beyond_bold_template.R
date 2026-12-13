# =============================================================================
# TEMPLATE for the main-paper GAMM analysis (to be run on the co-lead author's table)
#
# Questions (author's decision):
#   Q1  How does BOLD amplitude relate to vDFC (does it depend on task)?
#   Q2  (more important) How does age relate to vDFC AFTER controlling for BOLD amplitude,
#       and does that depend on task?  Reported with BOTH a smooth and a linear age term,
#       and side by side with the UNADJUSTED models fitted to the SAME rows, so the effect
#       of BOLD control can be read directly.
#
# Input table (same layout as the existing scripts, e.g. merged_vdfc_SC_outliers_removed.csv):
#   Subject_ID, age, sex,
#   vdfc_<mean|median|sd>_<rest|movie|smt>_<Short|Medium|Long>,
#   BOLD_Amplitude_<rest|movie|smt>
#
# Usage:  Rscript gamm_age_beyond_bold_template.R <input.csv> <output_dir> [windows] [measures]
#   e.g.  Rscript gamm_age_beyond_bold_template.R merged.csv out Medium mean,median,sd
#
# STATUS: written without access to the real amplitude data. Smoke-tested only on a table with
# DUMMY random amplitude (see test_template_with_dummy_amplitude.R); the numbers from that test
# are meaningless. Models mirror GAMM_vDFC_Age_relation_Short_WL.R (gam, Gaussian, k = 10,
# s(Subject, bs = "re"), ML for comparisons, REML for summaries).
# =============================================================================
suppressPackageStartupMessages({library(mgcv); library(dplyr); library(tidyr)})
set.seed(42)

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 2) stop("usage: Rscript gamm_age_beyond_bold_template.R <input.csv> <output_dir> [windows] [measures]")
in_csv  <- args[1]
out_dir <- args[2]
WINDOWS  <- if (length(args) >= 3) strsplit(args[3], ",")[[1]] else c("Medium", "Short", "Long")
MEASURES <- if (length(args) >= 4) strsplit(args[4], ",")[[1]] else c("mean", "median", "sd")
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
HAS_ITSADUG <- requireNamespace("itsadug", quietly = TRUE)

raw <- read.csv(in_csv, stringsAsFactors = FALSE)

# ------------------------------------------------------------------ long format per window
make_long <- function(window) {
  cols <- grep(paste0("^vdfc_(", paste(MEASURES, collapse = "|"), ")_(rest|movie|smt)_", window, "$"), names(raw), value = TRUE)
  v <- raw %>% select(Subject_ID, age, sex, all_of(cols)) %>%
    pivot_longer(all_of(cols), names_to = "col", values_to = "vDFC") %>%
    mutate(col = sub("^vdfc_", "", sub(paste0("_", window, "$"), "", col)),
           Measure = sub("_.*$", "", col), Condition = sub("^[a-z]+_", "", col))
  b <- raw %>% select(Subject_ID, starts_with("BOLD_Amplitude_")) %>%
    pivot_longer(starts_with("BOLD_Amplitude_"), names_to = "Condition", values_to = "BOLD") %>%
    mutate(Condition = tolower(sub("^BOLD_Amplitude_", "", Condition)))
  v %>% left_join(b, by = c("Subject_ID", "Condition")) %>%
    transmute(Subject = factor(Subject_ID), age = age, age10 = age / 10, Sex = factor(sex),
              Condition = factor(Condition, levels = c("rest", "movie", "smt")),
              Measure = Measure, vDFC = vDFC, BOLD = BOLD) %>%
    filter(complete.cases(.))
}

ml  <- function(f, d) gam(f, data = d, method = "ML")
reml <- function(f, d) gam(f, data = d, method = "REML")

cmp <- function(a, b, label, ctx) {
  an <- anova(a, b, test = "Chisq")
  cm <- if (HAS_ITSADUG) tryCatch(suppressMessages(itsadug::compareML(a, b, print.output = FALSE)$p.value), error = function(e) NA_real_) else NA_real_
  cbind(ctx, data.frame(comparison = label, AIC_null = AIC(a), AIC_full = AIC(b), dAIC = AIC(b) - AIC(a),
                        p_anova = tail(an[["Pr(>Chi)"]], 1), p_compareML = cm))
}

res_cmp <- list(); res_slope <- list(); res_smooth <- list(); res_diag <- list()

for (w in WINDOWS) {
  L <- make_long(w)
  for (m in MEASURES) {
    d <- L %>% filter(Measure == m)
    ctx <- data.frame(window = w, measure = m, n_rows = nrow(d), n_subjects = nlevels(droplevels(d$Subject)))
    cat(sprintf("\n--- window %s, measure %s: %d rows, %d subjects\n", w, m, nrow(d), ctx$n_subjects))

    # Q1: BOLD x task
    b0 <- ml(vDFC ~ s(BOLD, k = 10) + Condition + Sex + s(Subject, bs = "re"), d)
    b1 <- ml(vDFC ~ s(BOLD, by = Condition, k = 10) + Condition + Sex + s(Subject, bs = "re"), d)
    res_cmp[[length(res_cmp) + 1]] <- cmp(b0, b1, "Q1 BOLD smooth per task vs common", ctx)

    # Q2, ADJUSTED for BOLD
    a0 <- ml(vDFC ~ s(BOLD, by = Condition, k = 10) + Condition + Sex + s(Subject, bs = "re"), d)
    al <- ml(vDFC ~ age10 + s(BOLD, by = Condition, k = 10) + Condition + Sex + s(Subject, bs = "re"), d)
    as <- ml(vDFC ~ s(age, k = 10) + s(BOLD, by = Condition, k = 10) + Condition + Sex + s(Subject, bs = "re"), d)
    atl <- ml(vDFC ~ age10 + age10:Condition + s(BOLD, by = Condition, k = 10) + Condition + Sex + s(Subject, bs = "re"), d)
    ats <- ml(vDFC ~ s(age, by = Condition, k = 10) + s(BOLD, by = Condition, k = 10) + Condition + Sex + s(Subject, bs = "re"), d)
    res_cmp[[length(res_cmp) + 1]] <- cmp(a0, al, "Q2 ADJ: linear age vs none", ctx)
    res_cmp[[length(res_cmp) + 1]] <- cmp(a0, as, "Q2 ADJ: smooth age vs none", ctx)
    res_cmp[[length(res_cmp) + 1]] <- cmp(al, atl, "Q2 ADJ: linear age x task vs common linear", ctx)
    res_cmp[[length(res_cmp) + 1]] <- cmp(as, ats, "Q2 ADJ: smooth age x task vs common smooth", ctx)

    # Q2, UNADJUSTED (same rows, no BOLD term)
    u0 <- ml(vDFC ~ Condition + Sex + s(Subject, bs = "re"), d)
    ul <- ml(vDFC ~ age10 + Condition + Sex + s(Subject, bs = "re"), d)
    us <- ml(vDFC ~ s(age, k = 10) + Condition + Sex + s(Subject, bs = "re"), d)
    utl <- ml(vDFC ~ age10 + age10:Condition + Condition + Sex + s(Subject, bs = "re"), d)
    uts <- ml(vDFC ~ s(age, by = Condition, k = 10) + Condition + Sex + s(Subject, bs = "re"), d)
    res_cmp[[length(res_cmp) + 1]] <- cmp(u0, ul, "Q2 UNADJ: linear age vs none", ctx)
    res_cmp[[length(res_cmp) + 1]] <- cmp(u0, us, "Q2 UNADJ: smooth age vs none", ctx)
    res_cmp[[length(res_cmp) + 1]] <- cmp(ul, utl, "Q2 UNADJ: linear age x task vs common linear", ctx)
    res_cmp[[length(res_cmp) + 1]] <- cmp(us, uts, "Q2 UNADJ: smooth age x task vs common smooth", ctx)

    # per-task linear slopes per decade, adjusted and unadjusted (REML)
    for (adj in c(TRUE, FALSE)) {
      f <- if (adj) vDFC ~ 0 + Condition + Condition:age10 + Sex + s(BOLD, by = Condition, k = 10) + s(Subject, bs = "re")
           else     vDFC ~ 0 + Condition + Condition:age10 + Sex + s(Subject, bs = "re")
      g <- reml(f, d); pt <- summary(g)$p.table
      for (cn in levels(d$Condition)) {
        nm <- paste0("Condition", cn, ":age10")
        res_slope[[length(res_slope) + 1]] <- cbind(ctx, data.frame(task = cn, adjusted_for_BOLD = adj,
          slope_per_decade = pt[nm, "Estimate"], se = pt[nm, "Std. Error"], p = pt[nm, "Pr(>|t|)"]))
      }
    }

    # smooth-term tests (REML) of the adjusted smooth-age models (the figure annotations of the deck)
    gs  <- reml(formula(as), d);  ss <- summary(gs)$s.table
    gts <- reml(formula(ats), d); st <- summary(gts)$s.table
    pick <- function(tab, pat) { r <- grep(pat, rownames(tab), fixed = TRUE); tab[r, , drop = FALSE] }
    one <- pick(ss, "s(age)")
    res_smooth[[length(res_smooth) + 1]] <- cbind(ctx, data.frame(term = "s(age), common", edf = one[1, "edf"], p = one[1, "p-value"]))
    for (cn in levels(d$Condition)) {
      r <- pick(st, paste0("s(age):Condition", cn))
      res_smooth[[length(res_smooth) + 1]] <- cbind(ctx, data.frame(term = paste0("s(age):", cn), edf = r[1, "edf"], p = r[1, "p-value"]))
    }

    # diagnostics: is BOLD itself related to age and to vDFC?
    for (cn in levels(d$Condition)) {
      x <- d %>% filter(Condition == cn)
      res_diag[[length(res_diag) + 1]] <- cbind(ctx, data.frame(task = cn, r_age_BOLD = cor(x$age, x$BOLD), r_BOLD_vDFC = cor(x$BOLD, x$vDFC), r_age_vDFC = cor(x$age, x$vDFC)))
    }
  }
}

w <- function(x, f) write.csv(bind_rows(x), file.path(out_dir, f), row.names = FALSE)
w(res_cmp,    "model_comparisons.csv")
w(res_slope,  "task_slopes_adjusted_vs_unadjusted.csv")
w(res_smooth, "smooth_term_tests_adjusted.csv")
w(res_diag,   "diagnostics_age_BOLD_vDFC_correlations.csv")
cat("\nwritten to", out_dir, "\n")
