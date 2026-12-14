# ==============================================================================
# ACC subregions x error monitoring condition - complementary feedback analysis
# ------------------------------------------------------------------------------
# Input: table exported by beta_analysis.m, with one row per Participant x Run x
#        Trial x VOI and the columns:
#        Participant, Run, Instruction, Performance, Condition, VOI, sc, age, gender
#        (Run is the chronological run position, 1..6).
#
# This complementary analysis compares Response (without feedback) and Feedback
# (Response before feedback, recoded from Response_feedback in the input file).
# Unit of inference: participant (n = 10).
#
# STAGE 1 (per Participant x VOI):
#   Estimate Error - Correct within each Condition, adjusting for Run and Instruction.
#   The default stratified method computes weighted Error - Correct differences within
#   Run x Instruction  and averages them across runs.
#
# STAGE 2 (Performance-related effects):
#   Repeated-measures mixed model on the participant-level Error - Correct values
#   (2 conditions x 10 VOIs), fitted by REML with Satterthwaite and Kenward-Roger df.
#
# CELL TESTS:
#   One-sample t-tests for Error - Correct in each Condition x VOI cell, with Holm
#   correction across all cells; Cohen's d_z and Hedges' g_z are also computed.
#
# GRADIENT TEST:
#   For each participant and condition, fit Error - Correct as a linear function of
#   ventral-to-dorsal parcel position; test the slopes across participants.
#
# REGION ANALYSIS:
#   Average parcels within the final anatomical groups: sgACC (CG_A-C), pgACC (CG_D-F),
#   and dACC (CG_G-J). Fit the corresponding mixed model, cell tests, and paired
#   between-region comparisons.
#
# LEVELS VS BASELINE:
#   Test Error and Correct PSC levels against zero and retain the masked Error - Correct
#   interpretation as a complementary analysis.
# ==============================================================================

suppressPackageStartupMessages({
  library(lme4); library(lmerTest)
  library(dplyr); library(tidyr); library(ggplot2)
})

# ------------------------------- CONFIGURATION --------------------------------
CFG <- list(
  data_file   = "F:/ACC_subregions_data/mixed_model_acc_subregions_errF_pernet_tsnr20.xls",   # .csv, .xls or .xlsx
  out_dir     = "F:/ACCsubregions_data/results_feedback",
  cond_levels = c("Response", "Feedback"),
  cond_recode = c(Response_feedback = "Feedback"),  # recode the label used in the input file
  voi_levels  = paste0("CG_", LETTERS[1:10]),        # ordered ventral-to-dorsal
  fwer_method = "holm",                              # family = all Condition x VOI cells
  min_trials  = 5,                                   # warn if fewer Error/Correct trials
  exclude_voi = character(0),                        # e.g. "CG_J" to rerun everything without a parcel
  exclude_runs = integer(0),                         # e.g. 1 to drop the first run (sensitivity analysis)
  mask_p = 0.05,                                     # nominal threshold used to classify levels relative to baseline
  stage1 = "stratified",                             # "stratified" (simple averages within Run x Instruction) or "regression" (OLS per participant x VOI)
  strat_weights = "precision",                       # stratified only: "precision" (nE*nC/(nE+nC)) or "equal" across instructions
  # Final anatomical grouping used in the manuscript.
  regions = list(sgACC = paste0("CG_", c("A", "B", "C")),
                 pgACC = paste0("CG_", c("D", "E", "F")),
                 dACC  = paste0("CG_", c("G", "H", "I", "J")))
)
CFG$voi_levels <- setdiff(CFG$voi_levels, CFG$exclude_voi)
dir.create(CFG$out_dir, showWarnings = FALSE, recursive = TRUE)
options(contrasts = c("contr.sum", "contr.poly"))    # sum coding -> Type III tests
out <- function(f) file.path(CFG$out_dir, f)

# --------------------------------- DATA PREP ----------------------------------
raw <- if (grepl("xlsx?$", CFG$data_file)) readxl::read_excel(CFG$data_file) else
  read.csv(CFG$data_file, stringsAsFactors = FALSE)
nV <- length(CFG$voi_levels)

raw$Condition <- dplyr::recode(raw$Condition, !!!CFG$cond_recode)
bad <- setdiff(unique(raw$Condition), CFG$cond_levels)
if (length(bad) > 0) stop("Condition labels not in cond_levels (would be silently dropped): ", paste(bad, collapse = ", "))

d <- raw |>
  mutate(Participant = factor(Participant),
         Condition   = factor(Condition, levels = CFG$cond_levels),
         VOI         = factor(VOI, levels = CFG$voi_levels),
         Instruction = factor(Instruction),
         Performance = factor(Performance, levels = c("Correct", "Error")),
         Perf        = ifelse(Performance == "Error", 0.5, -0.5),   # Error - Correct = 1 unit
         Run         = as.integer(Run),
         gender      = factor(gender)) |>
  filter(!is.na(Condition), !is.na(VOI), !is.na(sc))
stopifnot("Performance must be Correct/Error" = !any(is.na(d$Performance)))

# Error rate per run (computed BEFORE any run is excluded). Each run belongs to one
# condition in the complementary Response-versus-Feedback analysis.
err_run <- d |> filter(VOI == CFG$voi_levels[1]) |> group_by(Participant, Run, Condition) |>
  summarise(n_trials = n(), err_rate = mean(Performance == "Error"), .groups = "drop")
err_tab <- err_run |> group_by(Run, Condition) |>
  summarise(n_participants = n(), mean_err_rate = mean(err_rate), sd_err_rate = sd(err_rate), .groups = "drop")
err_tab_all <- err_run |> group_by(Run) |>
  summarise(n_participants = n(), mean_err_rate = mean(err_rate), sd_err_rate = sd(err_rate), .groups = "drop")
cat("\n== Error rate by run (Response and Feedback combined; mean across participants) ==\n"); print(as.data.frame(err_tab_all))
cat("\n== Error rate by run and condition ==\n"); print(as.data.frame(err_tab))
write.csv(err_tab, out("error_rate_by_run_and_condition.csv"), row.names = FALSE)
write.csv(err_tab_all, out("error_rate_by_run_response_feedback_combined.csv"), row.names = FALSE)

if (length(CFG$exclude_runs) > 0) {
  cat("\n*** Runs excluded from all analyses:", paste(CFG$exclude_runs, collapse = ", "), "***\n")
  d <- d |> filter(!Run %in% CFG$exclude_runs)
}

run_center <- mean(sort(unique(d$Run)))              # 3.5 when runs are 1..6
d <- d |> mutate(Run_f = factor(Run), Run_c = Run - run_center)

subj <- d |> distinct(Participant, age, gender) |> mutate(age_c = age - mean(age))
stopifnot("age/gender must be constant within participant" = nrow(subj) == nlevels(d$Participant))
run_map <- d |> distinct(Participant, Run, Condition)

cat("\n== Trials per Participant x Condition x Performance (one VOI) ==\n")
cnt <- d |> filter(VOI == CFG$voi_levels[1]) |> count(Participant, Condition, Performance) |>
  pivot_wider(names_from = Performance, values_from = n, values_fill = 0)
print(as.data.frame(cnt))
write.csv(cnt, out("trial_counts.csv"), row.names = FALSE)
if (any(cnt$Error < CFG$min_trials | cnt$Correct < CFG$min_trials))
  warning("Some Participant x Condition cells have <", CFG$min_trials,
          " Error or Correct trials: their Stage-1 contrasts are noisy.")

# ==============================================================================
# STAGE 1   (CFG$stage1 = "regression", the OLS described above, or "stratified": simple
#            averages within Run x Instruction strata, see stage1_strat_one below)
# ==============================================================================
stage1_one <- function(x) {
  x   <- droplevels(x)
  fit <- lm(sc ~ 0 + Run_f + Instruction + Perf:Condition + Perf:Run_c, data = x,
            contrasts = list(Instruction = "contr.sum"))
  cf  <- summary(fit)$coefficients; rn <- rownames(cf)   # aliased terms are dropped here
  dif <- cf[grepl("^Perf:Condition", rn), , drop = FALSE]
  mns <- cf[grepl("^Run_f", rn), , drop = FALSE]
  list(
    diff  = tibble(Condition = sub("^Perf:Condition", "", rownames(dif)),
                   diff = dif[, 1], se = dif[, 2], df = fit$df.residual),
    mean  = tibble(Run = as.integer(sub("^Run_f", "", rownames(mns))), mean = mns[, 1]))
}
# ---- Alternative Stage 1 (CFG$stage1 = "stratified"): no regression, only averages -------
# For each participant x VOI:
#   1. mean Error and mean Correct trial PSC within each Run x Instruction;
#   2. in strata that have both, Error - Correct (weights within a run: precision-type
#      nE*nC/(nE+nC), or equal across instructions);
#   3. average of the strata within a run, then equal average over the runs of the condition
#      that have a defined difference. Error and Correct levels use the SAME weights, so
#      Error level - Correct level = the difference exactly.
# Comparisons are made within run and instruction, so both are controlled without a model.
stage1_strat_one <- function(x) {
  x <- droplevels(x)
  cell <- x |> group_by(Run, Condition, Instruction, Performance) |>
    summarise(m = mean(sc), n = n(), ss = sum((sc - mean(sc))^2), .groups = "drop")
  s2 <- sum(cell$ss) / max(1, sum(cell$n - 1))
  st <- cell |> pivot_wider(names_from = Performance, values_from = c(m, n, ss)) |>
    filter(!is.na(m_Error), !is.na(m_Correct)) |>
    mutate(wt = if (CFG$strat_weights == "precision") n_Error * n_Correct / (n_Error + n_Correct) else 1,
           v = s2 * (1 / n_Error + 1 / n_Correct))
  rl <- st |> group_by(Run, Condition) |>
    summarise(E = weighted.mean(m_Error, wt), C = weighted.mean(m_Correct, wt),
              vr = sum((wt / sum(wt))^2 * v), .groups = "drop")
  cl <- rl |> group_by(Condition) |>
    summarise(Error = mean(E), Correct = mean(C), diff = mean(E - C), se = sqrt(sum(vr)) / n(), .groups = "drop") |>
    mutate(Condition = as.character(Condition), df = sum(cell$n) - nrow(cell))
  mn <- x |> group_by(Run, Instruction) |> summarise(m = mean(sc), .groups = "drop") |>
    group_by(Run) |> summarise(mean = mean(m), .groups = "drop")
  list(diff = cl, mean = mn)
}

st1 <- if (CFG$stage1 == "stratified") {
  d |> group_by(Participant, VOI) |> group_map(~{
    r <- stage1_strat_one(.x)
    list(diff = r$diff |> mutate(Participant = .y$Participant, VOI = .y$VOI),
         mean = r$mean |> mutate(Participant = .y$Participant, VOI = .y$VOI))
  })
} else d |> group_by(Participant, VOI) |> group_map(~{
  r <- stage1_one(.x)
  list(diff  = r$diff  |> mutate(Participant = .y$Participant, VOI = .y$VOI),
       mean  = r$mean  |> mutate(Participant = .y$Participant, VOI = .y$VOI))
})
diff_df <- bind_rows(lapply(st1, `[[`, "diff")) |>
  mutate(Condition = factor(Condition, levels = CFG$cond_levels),
         VOI = factor(VOI, levels = CFG$voi_levels)) |>
  left_join(subj, by = "Participant")
mean_df <- bind_rows(lapply(st1, `[[`, "mean")) |>
  left_join(run_map, by = c("Participant", "Run")) |>
  mutate(VOI = factor(VOI, levels = CFG$voi_levels), RunOrder = factor(Run),
         Run = factor(Run)) |>
  left_join(subj, by = "Participant")
write.csv(diff_df, out("stage1_participant_contrasts.csv"), row.names = FALSE)

# ==============================================================================
# STAGE 2: Performance-related effects (Error - Correct)
# ==============================================================================
m2a <- lmer(diff ~ Condition * VOI + age_c + gender +
              (1 | Participant) + (1 | Participant:Condition) + (1 | Participant:VOI),
            data = diff_df, REML = TRUE)
a2a_S <- anova(m2a, type = 3, ddf = "Satterthwaite")
cat("\n== Stage 2: Type III F (Satterthwaite) ==\n"); print(a2a_S)
cat("\n== Stage 2: Type III F (Kenward-Roger) ==\n")
a2a_KR <- tryCatch({ r <- anova(m2a, type = 3, ddf = "Kenward-Roger"); print(r); r },
                   error = function(e) { message("KR failed: ", e$message); NULL })
perf_main <- summary(m2a, ddf = "Satterthwaite")$coefficients["(Intercept)", , drop = FALSE]
cat("\n== Performance main effect (intercept) ==\n"); print(perf_main)
cat("Singular fit:", isSingular(m2a), "\n"); print(VarCorr(m2a), comp = "Variance")
capture.output(print(a2a_S), print(a2a_KR), print(perf_main), print(VarCorr(m2a), comp = "Variance"),
               file = out("stage2_results.txt"))

# Table with the effects named as in the original factorial design. Because the dependent
# variable is Error - Correct, every term of this model is a Performance effect:
#   intercept -> Performance (main effect); Condition -> Performance x Condition; ...
#   age / gender -> moderation of the Performance effect by the (between-participant) covariate.
eff_lab <- c(Condition = "Performance x Condition", VOI = "Performance x VOI",
             age_c = "Performance x age", gender = "Performance x gender",
             "Condition:VOI" = "Performance x Condition x VOI")
stage2a_table <- function(a, cf) {
  data.frame(Effect = c("Performance", unname(eff_lab[rownames(a)])),
             NumDF = c(1, a$NumDF), DenDF = c(cf[, "df"], a$DenDF),
             F = c(cf[, "t value"]^2, a[["F value"]]), p = c(cf[, "Pr(>|t|)"], a[["Pr(>F)"]]))
}
tab_S <- stage2a_table(a2a_S, summary(m2a, ddf = "Satterthwaite")$coefficients["(Intercept)", , drop = FALSE])
cat("\n== Stage 2, effects named as Performance terms (Satterthwaite) ==\n"); print(tab_S, digits = 4)
write.csv(tab_S, out("Stage2_Performance_effects_Satterthwaite.csv"), row.names = FALSE)
if (!is.null(a2a_KR)) {
  tab_K <- tryCatch(stage2a_table(a2a_KR, summary(m2a, ddf = "Kenward-Roger")$coefficients["(Intercept)", , drop = FALSE]),
                    error = function(e) NULL)
  if (!is.null(tab_K)) write.csv(tab_K, out("Stage2_Performance_effects_KenwardRoger.csv"), row.names = FALSE)
}

# ==============================================================================
# CELL TESTS: Error - Correct per Condition x VOI (family = all cells, Holm)
# ==============================================================================
dz_ci <- function(t, n, level = .95) {              # exact CI for paired d_z (non-central t)
  df <- n - 1; a <- (1 - level) / 2
  f  <- function(ncp, q) suppressWarnings(pt(t, df, ncp)) - q
  lo <- tryCatch(uniroot(f, c(-50, 50), q = 1 - a)$root, error = function(e) NA)
  hi <- tryCatch(uniroot(f, c(-50, 50), q = a)$root,     error = function(e) NA)
  c(lo, hi) / sqrt(n)
}
cells <- diff_df |> group_by(Condition, VOI) |>
  summarise(n = sum(!is.na(diff)), est = mean(diff, na.rm = TRUE), sd = sd(diff, na.rm = TRUE), .groups = "drop") |>
  mutate(se = sd / sqrt(n), t = est / se, df = n - 1, p_raw = 2 * pt(-abs(t), df),
         ci_lo = est - qt(.975, df) * se, ci_hi = est + qt(.975, df) * se,
         dz = est / sd, gz = dz * (1 - 3 / (4 * df - 1)))
ci <- t(mapply(dz_ci, cells$t, cells$n)); cells$dz_lo <- ci[, 1]; cells$dz_hi <- ci[, 2]
cells$p_adj <- p.adjust(cells$p_raw, CFG$fwer_method)
# Benjamini-Hochberg false discovery rate (descriptive; not family-wise correction).
cells$p_fdr <- p.adjust(cells$p_raw, "BH")
star <- function(p) cut(p, c(-Inf, .001, .01, .05, Inf), labels = c("***", "**", "*", ""))
cells$sig <- star(cells$p_adj)
write.csv(cells, out("Feedback_cellwise_Error_minus_Correct.csv"), row.names = FALSE)
cat("\n== Error - Correct per Condition x VOI (", nrow(cells), "tests,", CFG$fwer_method, ") ==\n")
print(as.data.frame(cells |> select(Condition, VOI, n, est, se, t, p_raw, p_adj, p_fdr, dz, dz_lo, dz_hi) |>
                      mutate(across(where(is.numeric), ~signif(., 3)))))

# ==============================================================================
# GRADIENT TEST (participant level)
# ==============================================================================
# For each participant and condition, fit Error - Correct as a linear function of
# parcel position (1 = most ventral; nV = most dorsal). Test the slopes across participants.
grad <- diff_df |> mutate(pos = as.integer(VOI)) |> group_by(Participant, Condition) |>
  summarise(slope = coef(lm(diff ~ pos))[2], .groups = "drop")
grad_tbl <- grad |> group_by(Condition) |> summarise(
  n = n(), n_slope_pos = sum(slope > 0),
  slope_mean = mean(slope), slope_sd = sd(slope), p_slope = t.test(slope)$p.value,
  .groups = "drop") |>
  mutate(p_slope_holm = p.adjust(p_slope, "holm"))
cat("\n== Gradient test (slope t-test; Holm correction across conditions) ==\n")
print(as.data.frame(grad_tbl |> mutate(across(where(is.numeric), ~signif(., 3)))))
write.csv(grad_tbl, out("gradient_by_condition.csv"), row.names = FALSE)
write.csv(grad, out("gradient_per_participant.csv"), row.names = FALSE)

# ==============================================================================
# EFFECT SIZES for the omnibus tests, the Performance main effect, and the gradient
# ==============================================================================
# * omnibus F tests (Stage 2): partial eta squared = F*df1 / (F*df1 + df2) (approximate with
#   Satterthwaite df; no CI given). The Performance main effect is a one-sample test of the
#   participants' mean Error-Correct, so it also gets d_z with an exact 95% CI.
# * gradient: d_z of the participant slopes (mean / SD across participants), with an
#   exact 95% CI based on the non-central t distribution.
peta <- function(F, df1, df2) F * df1 / (F * df1 + df2)
es_tbl <- function(x, pre) {
  x <- x[!is.na(x)]; n <- length(x); tt <- unname(t.test(x)$statistic); ci <- dz_ci(tt, n)
  setNames(tibble(mean(x) / sd(x), ci[1], ci[2]), paste0(pre, c("_dz", "_dz_lo", "_dz_hi")))
}
pm <- diff_df |> group_by(Participant) |> summarise(m = mean(diff, na.rm = TRUE), .groups = "drop")
perf_es <- es_tbl(pm$m, "perf")
tab_S$partial_eta2 <- peta(tab_S$F, tab_S$NumDF, tab_S$DenDF)
tab_S$dz <- NA_real_; tab_S$dz_lo <- NA_real_; tab_S$dz_hi <- NA_real_
tab_S[tab_S$Effect == "Performance", c("dz", "dz_lo", "dz_hi")] <- as.list(perf_es)
cat("\n== Stage 2 effects with effect sizes (partial eta^2; d_z for the Performance main effect) ==\n")
print(tab_S, digits = 3)
write.csv(tab_S, out("Stage2_Performance_effects_Satterthwaite.csv"), row.names = FALSE)

es_grad <- grad |> group_by(Condition) |>
  group_modify(~ es_tbl(.x$slope, "slope"))
grad_tbl <- grad_tbl |> left_join(es_grad, by = "Condition")
cat("\n== Gradient effect sizes (d_z with exact 95% CI) ==\n")
print(as.data.frame(es_grad |> mutate(across(where(is.numeric), ~signif(., 3)))))
write.csv(grad_tbl, out("gradient_by_condition.csv"), row.names = FALSE)

# ==============================================================================
# REGION ANALYSIS: sgACC / pgACC / dACC (mean of the parcels of each region)
# ==============================================================================
# Stage-1 coefficients are linear in the data and share the same design matrix across
# parcels, so the mean of the parcel-level Error-Correct values equals the Error-Correct
# of the region-averaged PSC. Parcels not assigned to a region are not used here.
region_analysis <- function(regions, tag, omnibus = FALSE) {
  rn <- names(regions); fn <- function(x) out(paste0("Region_", tag, "_", x))
  rd <- bind_rows(lapply(rn, function(r)
    diff_df |> filter(VOI %in% regions[[r]]) |> group_by(Participant, Condition) |>
      summarise(diff = mean(diff), .groups = "drop") |> mutate(Region = r))) |>
    mutate(Region = factor(Region, levels = rn)) |> left_join(subj, by = "Participant")
  cat("\n\n########## REGION ANALYSIS:", tag, "##########\n")
  for (r in rn) cat(" ", r, ":", paste(regions[[r]], collapse = ","), "\n")

  if (omnibus) {
    mr <- lmer(diff ~ Condition * Region + age_c + gender +
                 (1 | Participant) + (1 | Participant:Condition) + (1 | Participant:Region), data = rd, REML = TRUE)
    cat("\n== Regions, Stage 2: Type III F (Satterthwaite) ==\n"); print(anova(mr, type = 3, ddf = "Satterthwaite"))
    cat("== Regions, Stage 2: Type III F (Kenward-Roger) ==\n")
    tryCatch(print(anova(mr, type = 3, ddf = "Kenward-Roger")), error = function(e) message("KR failed: ", e$message))
    print(summary(mr, ddf = "Satterthwaite")$coefficients["(Intercept)", , drop = FALSE]); cat("Singular fit:", isSingular(mr), "\n")
    capture.output(print(anova(mr, type = 3, ddf = "Satterthwaite")), file = fn("stage2.txt"))
    # Effect sizes (partial eta^2 = F*df1/(F*df1+df2), approximate with Satterthwaite df).
    # The intercept is the Performance effect (not listed by anova): F = t^2 with 1 df.
    at <- as.data.frame(anova(mr, type = 3, ddf = "Satterthwaite"))
    tab_r <- data.frame(Effect = rownames(at), NumDF = at$NumDF, DenDF = at$DenDF, F = at$`F value`, p = at$`Pr(>F)`)
    ic <- summary(mr, ddf = "Satterthwaite")$coefficients["(Intercept)", ]
    tab_r <- rbind(data.frame(Effect = "(Intercept)", NumDF = 1, DenDF = unname(ic["df"]),
                              F = unname(ic["t value"])^2, p = unname(ic["Pr(>|t|)"])), tab_r)
    tab_r$maps_to <- c("Performance", "Performance x Condition", "Performance x Region", "Performance x Condition x Region")[
      match(tab_r$Effect, c("(Intercept)", "Condition", "Region", "Condition:Region"))]
    tab_r$partial_eta2 <- peta(tab_r$F, tab_r$NumDF, tab_r$DenDF)
    cat("\n== Regions, Stage 2 effects with partial eta^2 ==\n"); print(tab_r, digits = 3)
    write.csv(tab_r, fn("stage2_effects.csv"), row.names = FALSE)
  }
  # Error - Correct per Condition x Region (family = conditions x regions, Holm)
  cl <- rd |> group_by(Condition, Region) |>
    summarise(n = sum(!is.na(diff)), est = mean(diff), sd = sd(diff), .groups = "drop") |>
    mutate(se = sd / sqrt(n), t = est / se, df = n - 1, p_raw = 2 * pt(-abs(t), df),
           ci_lo = est - qt(.975, df) * se, ci_hi = est + qt(.975, df) * se,
           dz = est / sd, gz = dz * (1 - 3 / (4 * df - 1)))
  ci <- t(mapply(dz_ci, cl$t, cl$n)); cl$dz_lo <- ci[, 1]; cl$dz_hi <- ci[, 2]
  cl$p_adj <- p.adjust(cl$p_raw, CFG$fwer_method); cl$sig <- star(cl$p_adj)
  cat("\n== Error - Correct per Condition x Region (", nrow(cl), "tests,", CFG$fwer_method, ") ==\n")
  print(as.data.frame(cl |> select(Condition, Region, n, est, se, t, p_raw, p_adj, dz, dz_lo, dz_hi) |>
                        mutate(across(where(is.numeric), ~signif(., 3)))))
  # Differences between regions within each condition (paired across participants)
  prs <- combn(rn, 2, simplify = FALSE)
  pw <- bind_rows(lapply(levels(rd$Condition), function(cn) bind_rows(lapply(prs, function(pr) {
    w <- rd |> filter(Condition == cn) |> select(Participant, Region, diff) |>
      pivot_wider(names_from = Region, values_from = diff) |> drop_na(all_of(pr))
    x <- w[[pr[2]]] - w[[pr[1]]]; tt <- t.test(x)
    tibble(Condition = cn, contrast = paste(pr[2], "-", pr[1]), n = length(x), est = mean(x), se = unname(tt$stderr),
           ci_lo = tt$conf.int[1], ci_hi = tt$conf.int[2], t = unname(tt$statistic),
           df = unname(tt$parameter), p_raw = tt$p.value, dz = mean(x) / sd(x), n_pos = sum(x > 0))
  })))) |> mutate(p_adj = p.adjust(p_raw, CFG$fwer_method), sig = star(p_adj))
  cat("\n== Differences between regions within condition (", nrow(pw), "tests,", CFG$fwer_method, ") ==\n")
  print(as.data.frame(pw |> mutate(across(where(is.numeric), ~signif(., 3)))))
  write.csv(cl, fn("cells.csv"), row.names = FALSE)
  write.csv(pw, fn("between_regions.csv"), row.names = FALSE)

  if (omnibus) {
    pr <- ggplot() + geom_hline(yintercept = 0, linetype = 3) +
      geom_line(data = rd, aes(Region, diff, group = Participant), colour = "grey70", linewidth = .35) +
      geom_pointrange(data = cl, aes(Region, est, ymin = ci_lo, ymax = ci_hi), colour = "firebrick") +
      geom_text(data = cl, aes(Region, ci_hi, label = sig), vjust = -.3, size = 5) +
      facet_wrap(~Condition) + labs(x = NULL, y = "Error - Correct (PSC, adjusted)",
        caption = paste0("Grey: participants. Red: mean and 95% CI. Stars: ", CFG$fwer_method, " over condition x region tests."))
    ggsave(fn("figure.png"), pr, width = 8, height = 4, dpi = 200)
  }
  invisible(list(cells = cl, between = pw))
}
reg_main <- region_analysis(CFG$regions, "main", omnibus = TRUE)

# ==============================================================================
# FIGURES (stars come from the same table as the cell-wise results)
# ==============================================================================
gm <- cells |> mutate(x = as.integer(VOI))
p1 <- ggplot() + geom_hline(yintercept = 0, linetype = 3) +
  geom_line(data = diff_df |> mutate(x = as.integer(VOI)), aes(x, diff, group = Participant),
            colour = "grey70", linewidth = .35) +
  geom_pointrange(data = gm, aes(x, est, ymin = ci_lo, ymax = ci_hi), colour = "firebrick") +
  geom_line(data = gm, aes(x, est), colour = "firebrick") +
  geom_text(data = gm, aes(x, ci_hi, label = sig), vjust = -.3, size = 5) +
  scale_x_continuous(breaks = 1:nV, labels = LETTERS[1:nV]) + facet_wrap(~Condition) +
  labs(x = "ACC subregion (ventral-to-dorsal)", y = "Error - Correct (PSC, adjusted)",
       caption = paste0("Grey: participants. Red: mean and 95% CI (t, df = n-1). Stars: ", CFG$fwer_method, " over all cells."))
ggsave(out("Fig_Error_minus_Correct_participant_profiles.png"), p1, width = 11, height = 4, dpi = 200)

if (CFG$stage1 == "stratified") {
  # levels come directly from the stratified averages (same weights as the difference)
  ce <- diff_df |> select(Participant, Condition, VOI, diff, Error, Correct) |>
    pivot_longer(c(Error, Correct), names_to = "Performance", values_to = "psc")
} else {
  mid <- mean_df |> group_by(Participant, Condition, VOI) |> summarise(mid = mean(mean), .groups = "drop")
  ce <- diff_df |> select(Participant, Condition, VOI, diff) |>
    inner_join(mid, by = c("Participant", "Condition", "VOI")) |>
    mutate(Error = mid + diff / 2, Correct = mid - diff / 2) |>
    pivot_longer(c(Error, Correct), names_to = "Performance", values_to = "psc")
}
ce_s <- ce |> group_by(Condition, VOI, Performance) |>
  summarise(m = mean(psc), se = sd(psc) / sqrt(n()), n = n(), .groups = "drop") |>
  mutate(lo = m - qt(.975, n - 1) * se, hi = m + qt(.975, n - 1) * se, x = as.integer(VOI))
p2 <- ggplot(ce_s, aes(x, m, colour = Performance, group = Performance)) +
  geom_hline(yintercept = 0, linetype = 3) + geom_line() + geom_pointrange(aes(ymin = lo, ymax = hi), size = .3) +
  geom_text(data = gm, aes(x, y = Inf, label = sig), inherit.aes = FALSE, vjust = 1.5, size = 5) +
  scale_x_continuous(breaks = 1:nV, labels = LETTERS[1:nV]) + facet_wrap(~Condition) +
  labs(x = "ACC subregion (ventral-to-dorsal)", y = "PSC (adjusted)",
       caption = ifelse(CFG$stage1 == "stratified",
         "Weighted means of error and correct trials within run and instruction (see Methods). Error bars: 95% CI of the mean across participants; stars refer to the Error-Correct difference.",
         "Error/Correct values reconstructed as run-level mean +/- half the Error-Correct difference. Error bars: 95% CI of the mean across participants; stars refer to the difference."))
ggsave(out("Fig_Correct_vs_Error.png"), p2, width = 11, height = 4, dpi = 200)

p3 <- ggplot(diff_df |> mutate(x = as.integer(VOI)), aes(x, diff, ymin = diff - 1.96 * se, ymax = diff + 1.96 * se)) +
  geom_hline(yintercept = 0, linetype = 3) + geom_pointrange(size = .2) +
  scale_x_continuous(breaks = 1:nV, labels = LETTERS[1:nV]) + facet_grid(Participant ~ Condition) +
  labs(x = "ACC subregion", y = "Error - Correct (+/- 95% CI, trial-level)")
ggsave(out("FigS_individual_participants.png"), p3, width = 9, height = 1.1 * nlevels(d$Participant) + 1, dpi = 150)

# ==============================================================================
# LEVELS vs BASELINE and "MASKED" Error - Correct (reviewer: activation vs deactivation)
# ==============================================================================
# PSC = beta / run mean x 100, so 0 = implicit baseline of the first-level GLM (time not
# modelled by any regressor). Error and Correct levels per participant come from Stage 1
# (stratified: weighted means of trial PSC; regression: run-level mean +/- diff/2). Each level is tested
# against 0 across participants. The ROI equivalent of an inclusive mask is:
#   Error > Correct is interpreted only where Error > baseline;
#   Correct > Error is interpreted only where Correct > baseline.
# p_conj = conjunction (intersection-union: max of the two p-values). The Error-Correct
# statistic itself is not changed by masking.
lev <- ce |> group_by(Condition, VOI, Performance) |>
  summarise(n = sum(!is.na(psc)), est = mean(psc), sd = sd(psc), .groups = "drop") |>
  mutate(se = sd / sqrt(n), t = est / se, df = n - 1, p_raw = 2 * pt(-abs(t), df),
         ci_lo = est - qt(.975, df) * se, ci_hi = est + qt(.975, df) * se)
lev$p_adj <- p.adjust(lev$p_raw, CFG$fwer_method)            # family = Condition x VOI x Performance
lev$level <- ifelse(lev$p_raw < CFG$mask_p, ifelse(lev$est > 0, "> 0", "< 0"), "n.s.")
write.csv(lev, out("Levels_vs_baseline_Error_Correct.csv"), row.names = FALSE)

lv <- lev |> select(Condition, VOI, Performance, est, p_raw, level) |>
  pivot_wider(names_from = Performance, values_from = c(est, p_raw, level))
reading <- function(diff, lc, le) {
  if (diff < 0) {
    if (lc == "> 0" && le == "> 0") "reduced activation in errors"
    else if (lc == "> 0") paste0("activation in correct; errors ", le)
    else if (le == "< 0") "stronger deactivation in errors"
    else "no significant level"
  } else {
    if (le == "> 0" && lc == "> 0") "greater activation in errors"
    else if (le == "> 0") paste0("activation in errors; correct ", lc)
    else if (lc == "< 0") "reduced deactivation in errors"
    else "no significant level"
  }
}
masked <- cells |> select(Condition, VOI, diff = est, p_diff = p_raw, p_diff_adj = p_adj) |>
  left_join(lv, by = c("Condition", "VOI")) |>
  mutate(direction = ifelse(diff > 0, "Error > Correct", "Error < Correct"),
         ref_level = ifelse(diff > 0, level_Error, level_Correct),
         p_ref = ifelse(diff > 0, p_raw_Error, p_raw_Correct),
         in_mask = ref_level == "> 0",
         p_conj = ifelse(in_mask, pmax(p_diff, p_ref), 1),
         reading = mapply(reading, diff, level_Correct, level_Error))
masked$p_conj_adj <- p.adjust(masked$p_conj, CFG$fwer_method)
write.csv(masked, out("Masked_Error_minus_Correct.csv"), row.names = FALSE)
cat("\n== Levels vs baseline (", nrow(lev), "tests; level called at uncorrected p <", CFG$mask_p, ") ==\n")
print(as.data.frame(lev |> select(Condition, VOI, Performance, est, ci_lo, ci_hi, p_raw, p_adj, level) |>
                      mutate(across(where(is.numeric), ~signif(., 3)))))
cat("\n== Error - Correct with its mask (cells with nominal p < .05 for the contrast) ==\n")
print(as.data.frame(masked |> filter(p_diff < .05) |>
        select(Condition, VOI, diff, p_diff, level_Correct, level_Error, in_mask, p_conj, reading) |>
        mutate(across(where(is.numeric), ~signif(., 3)))))
cat("\nCells inside the mask:", sum(masked$in_mask), "of", nrow(masked),
    "| inside the mask with nominal contrast p < .05:", sum(masked$in_mask & masked$p_diff < .05), "\n")

# Figure: Error and Correct levels with 95% CI against zero (baseline)
pl4 <- ggplot(lev |> mutate(x = as.integer(VOI)), aes(x, est, colour = Performance, group = Performance)) +
  geom_hline(yintercept = 0, linetype = 3) + geom_line() + geom_pointrange(aes(ymin = ci_lo, ymax = ci_hi), size = .3) +
  scale_x_continuous(breaks = 1:nV, labels = LETTERS[1:nV]) + facet_wrap(~Condition) +
  labs(x = "ACC subregion (ventral-to-dorsal)", y = "PSC vs baseline (adjusted)",
       caption = "95% CI across participants; zero = implicit baseline of the first-level GLM.")
ggsave(out("Fig_Levels_vs_baseline.png"), pl4, width = 11, height = 4, dpi = 200)

# ==============================================================================
# FINAL MODEL SPECIFICATION (for the Methods / reviewer response)
# ==============================================================================
writeLines(c(
  "STAGE 1 (participant x VOI):",
  if (CFG$stage1 == "stratified") {
    paste0("  Error - Correct within Run x Instruction strata; ", CFG$strat_weights,
           " weights within runs and equal weighting across runs")
  } else {
    "  OLS: sc ~ 0 + Run(factor) + Instruction(sum-coded) + Perf:Condition + Perf:Run_c"
  },
  paste0("  Perf = +0.5 Error / -0.5 Correct; Run_c = Run - ", run_center,
         "; Perf:Condition estimates Error - Correct per condition"),
  "STAGE 2 (REML; Satterthwaite and Kenward-Roger df; sum coding, Type III):",
  "  diff ~ Condition * VOI + age_c + gender + (1|Participant) + (1|Participant:Condition) + (1|Participant:VOI)",
  "  Intercept = Performance; Condition = Performance x Condition; VOI = Performance x VOI; Condition:VOI = Performance x Condition x VOI",
  paste0("CELL TESTS: one-sample t-tests per Condition x VOI; ", CFG$fwer_method,
         " correction across ", nrow(cells), " cells; Cohen's d_z and Hedges' g_z"),
  paste0("GRADIENT TEST: participant-level linear slopes across ventral-to-dorsal parcel position; ",
         "one-sample t-tests across participants; Holm correction across conditions"),
  "REGION ANALYSIS: sgACC = CG_A-C; pgACC = CG_D-F; dACC = CG_G-J",
  "  diff ~ Condition * Region + age_c + gender + (1|Participant) + (1|Participant:Condition) + (1|Participant:Region)",
  paste0("  Cell tests and paired between-region comparisons; ", CFG$fwer_method,
         " correction across the relevant families of tests"),
  paste0("LEVELS VS BASELINE: Error and Correct PSC levels tested against zero; nominal level threshold p < ",
         CFG$mask_p, "; masked Error - Correct interpretation uses the corresponding positive level; ",
         CFG$fwer_method, " correction across Condition x VOI cells"),
  paste0("Runs excluded: ", ifelse(length(CFG$exclude_runs) == 0, "none", paste(CFG$exclude_runs, collapse = ", ")),
         " | VOIs excluded: ", ifelse(length(CFG$exclude_voi) == 0, "none", paste(CFG$exclude_voi, collapse = ", ")),
         " | Run_c centred at ", run_center)),
  out("model_specification.txt"))
capture.output(sessionInfo(), file = out("sessionInfo.txt"))
cat("\nDone. Outputs in:", normalizePath(CFG$out_dir), "\n")
