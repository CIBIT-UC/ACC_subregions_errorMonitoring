# ============================================================
# Behavioral analysis: error rate
# Main model: linear mixed-effects model (LMM; lmerTest)
# ============================================================

library(readxl)
library(dplyr)
library(lme4)
library(lmerTest)
library(emmeans)

# Return pairwise contrasts with both unadjusted and Holm-adjusted p-values.
with_raw <- function(ph) {
  df <- as.data.frame(ph)
  df$p_raw <- as.data.frame(test(ph, adjust = "none"))$p.value
  names(df)[names(df) == "p.value"] <- "p_holm"
  df
}

# ---------- CONFIGURATION ----------
data_file <- "F:/ACCsubregions_data/mixedModel_behaviouralData_new.xls"
sheet     <- "Folha1"
out_dir   <- "behaviour_out"
n_trials  <- 12
cond_keep <- c("Response", "Feedback")  # Observation is excluded because errors are fixed by design.

dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

# ---------- DATA PREPARATION ----------
d <- read_excel(data_file, sheet = sheet) |> as.data.frame()

# Expected columns: Participant, Run, Condition, Instruction, Error_rate, Age, Gender.
d <- d |> filter(Condition %in% cond_keep)

# Convert percentages to proportions if necessary.
if (max(d$Error_rate, na.rm = TRUE) > 1) {
  d$Error_rate <- d$Error_rate / 100
}

# Check that error rates are valid proportions and correspond to the number of trials.
stopifnot(all(is.na(d$Error_rate) | (d$Error_rate >= 0 & d$Error_rate <= 1)))
stopifnot(all(
  is.na(d$Error_rate) |
    abs(d$Error_rate * n_trials - round(d$Error_rate * n_trials)) < 1e-6
))

d$Participant <- factor(d$Participant)
d$Condition   <- factor(d$Condition, levels = cond_keep)
d$Instruction <- factor(d$Instruction)
d$Gender      <- factor(d$Gender)
d$Run_f       <- factor(d$Run, levels = sort(unique(d$Run)))
d$Age_c       <- d$Age - mean(d$Age, na.rm = TRUE)

cat(
  "Observations:", nrow(d),
  "| participants:", nlevels(d$Participant),
  "| observations with zero errors:",
  round(100 * mean(d$Error_rate == 0, na.rm = TRUE), 1), "%\n"
)

# Sum-to-zero contrasts are used for Type III tests.
options(contrasts = c("contr.sum", "contr.poly"))

# ---------- MAIN LMM ----------
# Run is modelled as a categorical factor, allowing its effect to vary across runs.
m_lmm <- lmer(
  Error_rate ~ Condition * Instruction * Run_f + Age_c + Gender +
    (1 | Participant) + (1 | Participant:Run_f),
  data = d,
  REML = TRUE
)

print(summary(m_lmm))
cat("\nSingular fit? ", isSingular(m_lmm), "\n")

# Type III tests with Satterthwaite degrees of freedom.
tab_lmm <- anova(m_lmm, type = 3, ddf = "Satterthwaite")
print(tab_lmm)

# Partial eta-squared: (F * numerator df) / (F * numerator df + denominator df).
tab_out <- as.data.frame(tab_lmm)
tab_out$partial_eta2 <- with(
  tab_out,
  (`F value` * NumDF) / (`F value` * NumDF + DenDF)
)
print(round(tab_out[, c("NumDF", "DenDF", "F value", "Pr(>F)", "partial_eta2")], 4))
write.csv(tab_out, file.path(out_dir, "LMM_TypeIII_Satterthwaite.csv"))

# ---------- POST HOC COMPARISONS ----------
# Pairwise comparisons between instructions, averaged over Condition and Run.
emm_instruction <- emmeans(m_lmm, ~ Instruction, lmer.df = "satterthwaite")
posthoc_instruction <- pairs(emm_instruction, adjust = "holm")

print(emm_instruction)
print(posthoc_instruction)
write.csv(
  with_raw(posthoc_instruction),
  file.path(out_dir, "LMM_posthoc_Instruction_Holm.csv"),
  row.names = FALSE
)

# Pairwise comparisons between runs, averaged over Condition and Instruction.
emm_run <- emmeans(m_lmm, ~ Run_f, lmer.df = "satterthwaite")
posthoc_run <- pairs(emm_run, adjust = "holm")

print(emm_run)
print(posthoc_run)
write.csv(
  with_raw(posthoc_run),
  file.path(out_dir, "LMM_posthoc_Run_Holm.csv"),
  row.names = FALSE
)

# Polynomial contrasts across runs, including the linear trend.
run_polynomial <- contrast(emm_run, "poly")
print(run_polynomial)
write.csv(
  as.data.frame(run_polynomial),
  file.path(out_dir, "LMM_Run_polynomial_contrasts.csv"),
  row.names = FALSE
)

# ---------- MODEL DIAGNOSTICS ----------
# Visual checks of residual normality, residual spread, and participant-level
# random-intercept normality. Interpret these plots alongside the model output.
png(file.path(out_dir, "LMM_residual_diagnostics.png"), 1800, 600, res = 150)
par(mfrow = c(1, 3))

model_residuals <- resid(m_lmm)
qqnorm(model_residuals, main = "Residual Q-Q plot")
qqline(model_residuals)

plot(
  fitted(m_lmm), model_residuals,
  xlab = "Fitted values", ylab = "Residuals",
  main = "Residuals vs. fitted values"
)
abline(h = 0, lty = 2)

qqnorm(
  ranef(m_lmm)$Participant[[1]],
  main = "Participant random-intercept Q-Q plot"
)
qqline(ranef(m_lmm)$Participant[[1]])

dev.off()

# ---------- DATA FOR FIGURES ----------
# Estimated marginal means are expressed as percentages for plotting.
instruction_df <- as.data.frame(emm_instruction)
run_df <- as.data.frame(emm_run)

write.csv(
  data.frame(
    Instruction = as.character(instruction_df$Instruction),
    Mean = 100 * instruction_df$emmean,
    SE = 100 * instruction_df$SE
  ),
  file.path(out_dir, "plot_instruction_emm.csv"),
  row.names = FALSE
)

write.csv(
  data.frame(
    Run = as.character(run_df$Run_f),
    Mean = 100 * run_df$emmean,
    SE = 100 * run_df$SE
  ),
  file.path(out_dir, "plot_run_emm.csv"),
  row.names = FALSE
)

instruction_pairs <- t(combn(nlevels(d$Instruction), 2))
run_pairs <- t(combn(nlevels(d$Run_f), 2))

write.csv(
  data.frame(
    i = instruction_pairs[, 1],
    j = instruction_pairs[, 2],
    p_holm = as.data.frame(posthoc_instruction)$p.value
  ),
  file.path(out_dir, "plot_instruction_sig.csv"),
  row.names = FALSE
)

write.csv(
  data.frame(
    i = run_pairs[, 1],
    j = run_pairs[, 2],
    p_holm = as.data.frame(posthoc_run)$p.value
  ),
  file.path(out_dir, "plot_run_sig.csv"),
  row.names = FALSE
)

# Individual error rates by participant, run, and condition (percentages).
participant_run <- aggregate(
  Error_rate ~ Participant + Run + Condition,
  d,
  mean
)
participant_run$Error_rate <- 100 * participant_run$Error_rate

write.csv(
  participant_run,
  file.path(out_dir, "plot_participant_run.csv"),
  row.names = FALSE
)

# ---------- EFFECT SIZES: INSTRUCTION COMPARISONS ----------
# Cohen's dz is calculated from participant-level mean differences.
# P-values are obtained from the LMM post hoc comparisons, not from these effect sizes.
participant_instruction_means <- tapply(
  d$Error_rate,
  list(d$Participant, d$Instruction),
  mean
)

ci_dz <- function(t_value, df, n, conf = 0.95) {
  alpha <- (1 - conf) / 2
  lower <- uniroot(
    function(ncp) pt(t_value, df, ncp) - (1 - alpha),
    c(t_value - 40, t_value + 40)
  )$root
  upper <- uniroot(
    function(ncp) pt(t_value, df, ncp) - alpha,
    c(t_value - 40, t_value + 40)
  )$root
  c(lower, upper) / sqrt(n)
}

instruction_pairs_for_dz <- combn(colnames(participant_instruction_means), 2)

dz_instruction <- do.call(
  rbind,
  lapply(seq_len(ncol(instruction_pairs_for_dz)), function(i) {
    difference <- participant_instruction_means[
      , instruction_pairs_for_dz[1, i]
    ] - participant_instruction_means[
      , instruction_pairs_for_dz[2, i]
    ]

    n <- sum(!is.na(difference))
    mean_difference <- mean(difference, na.rm = TRUE)
    sd_difference <- sd(difference, na.rm = TRUE)
    dz <- mean_difference / sd_difference
    ci <- ci_dz(dz * sqrt(n), n - 1, n)

    data.frame(
      contrast = paste(
        instruction_pairs_for_dz[1, i],
        "-",
        instruction_pairs_for_dz[2, i]
      ),
      n = n,
      mean_diff = mean_difference,
      sd_diff = sd_difference,
      dz = dz,
      dz_lo = ci[1],
      dz_hi = ci[2],
      gz = dz * (1 - 3 / (4 * (n - 1) - 1))
    )
  })
)

print(dz_instruction)
write.csv(
  dz_instruction,
  file.path(out_dir, "Instruction_pairwise_dz.csv"),
  row.names = FALSE
)

# ---------- SESSION INFORMATION ----------
writeLines(
  capture.output(sessionInfo()),
  file.path(out_dir, "sessionInfo_behaviour.txt")
)
