# ============================================================================
# SCR frequency and amplitude: Condition x Performance
#   Stage 1: one value per participant x Condition x Performance
#   Stage 2: separate LMMs for SCR frequency and amplitude
#            Fixed effects: Condition, Performance, their interaction,
#                           run order, age and gender
#            Random intercepts: Participant, Participant:Condition,
#                                Participant:Performance
# ============================================================================

suppressPackageStartupMessages({
  library(readxl)
  library(dplyr)
  library(lme4)
  library(lmerTest)
})

options(contrasts = c("contr.sum", "contr.poly"))  # Sum coding for Type III tests

CFG <- list(
  freq_file = "F:/ACCsubregions_data/results/EDA_SCR_frequency_05_6_all_conds.xls",
  amp_file  = "F:/ACCsubregions_data/results/EDA_SCR_amplitudes_05_6_all_conds.xls",
  out_dir   = "results_SCR",
  cond_levels = c("Response", "Feedback", "Observation"),
  perf_levels = c("Correct", "Error")
)

dir.create(CFG$out_dir, showWarnings = FALSE, recursive = TRUE)

# Partial eta-squared from the F statistic and its numerator/denominator df.
peta2 <- function(F, df1, df2) {
  F * df1 / (F * df1 + df2)
}

# Type III fixed-effects table using Satterthwaite denominator df.
effects_table <- function(model) {
  a <- anova(model, type = 3, ddf = "Satterthwaite")
  data.frame(
    Effect = rownames(a),
    Num_df = a$NumDF,
    Den_df = round(a$DenDF, 1),
    F = round(a$`F value`, 2),
    p = signif(a$`Pr(>F)`, 3),
    partial_eta2 = round(peta2(a$`F value`, a$NumDF, a$DenDF), 3),
    row.names = NULL
  )
}

# Descriptive statistics 
descriptive_summary <- function(data, dv, measure) {
  data %>%
    group_by(Condition, Performance) %>%
    summarise(
      Measure = measure,
      n_participants = sum(is.finite(.data[[dv]])),
      Mean = mean(.data[[dv]], na.rm = TRUE),
      SD = sd(.data[[dv]], na.rm = TRUE),
      .groups = "drop"
    ) %>%
    select(Measure, Condition, Performance, n_participants, Mean, SD)
}

# Fit and report one LMM for the specified SCR measure.
fit_report <- function(data, dv, tag) {
  model_data <- data %>% filter(is.finite(.data[[dv]]))

  model_formula <- as.formula(paste0(
    dv,
    " ~ Condition * Performance + run_pos_c + age_c + Gender",
    " + (1|Participant) + (1|Participant:Condition) + (1|Participant:Performance)"
  ))

  model <- lmer(model_formula, data = model_data, REML = TRUE)

  cat("\n=====", tag, "=====\n")
  print(formula(model))
  cat(
    "n observations =", nobs(model),
    "| n participants =", n_distinct(model_data$Participant),
    "| singular =", isSingular(model), "\n"
  )
  print(VarCorr(model), comp = "Variance")

  fixed_effects <- effects_table(model)
  print(fixed_effects)
  write.csv(
    fixed_effects,
    file.path(CFG$out_dir, paste0(tag, "_effects.csv")),
    row.names = FALSE
  )

  invisible(model)
}

# ============================== 1. FREQUENCY ================================
fr <- read_excel(CFG$freq_file) %>%
  mutate(
    Condition = factor(Condition, levels = CFG$cond_levels),
    Performance = factor(Performance, levels = CFG$perf_levels),
    Gender = factor(Gender),
    Participant = factor(Participant)
  )

# Average run-level SCR frequency within each participant x condition x performance.
# Runs with missing frequency values are excluded from the mean.
s1f <- fr %>%
  group_by(Participant, Condition, Performance) %>%
  summarise(
    SCR_freq = mean(SCR_freq, na.rm = TRUE),
    run_pos = mean(Run),
    n_runs = sum(is.finite(SCR_freq)),
    .groups = "drop"
  ) %>%
  left_join(distinct(fr, Participant, Age, Gender), by = "Participant") %>%
  mutate(
    age_c = Age - mean(distinct(., Participant, Age)$Age),
    run_pos_c = run_pos - mean(run_pos)
  )

write.csv(s1f, file.path(CFG$out_dir, "stage1_frequency.csv"), row.names = FALSE)
m_f <- fit_report(s1f, "SCR_freq", "Frequency")

# ============================== 2. AMPLITUDE ================================
am <- read_excel(CFG$amp_file) %>%
  mutate(
    Condition = factor(Condition, levels = CFG$cond_levels),
    Performance = factor(Performance, levels = CFG$perf_levels),
    Gender = factor(Gender),
    Participant = factor(Participant)
  )

# Average SCR amplitude within each participant x condition x performance.
s1a <- am %>%
  group_by(Participant, Condition, Performance) %>%
  summarise(
    SCR_amp = mean(SCR_amp),
    n_scr = n(),
    run_pos = mean(Run),
    .groups = "drop"
  ) %>%
  left_join(distinct(am, Participant, Age, Gender), by = "Participant") %>%
  mutate(
    age_c = Age - mean(distinct(., Participant, Age)$Age),
    run_pos_c = run_pos - mean(run_pos)
  )

write.csv(s1a, file.path(CFG$out_dir, "stage1_amplitude.csv"), row.names = FALSE)

cat("\nParticipant x Condition x Performance cells in the amplitude data:\n")
print(with(s1a, table(Condition, Performance)))

m_a <- fit_report(s1a, "SCR_amp", "Amplitude")

# Descriptive means and SDs by condition and performance.
scr_descriptives <- bind_rows(
  descriptive_summary(s1f, "SCR_freq", "SCR frequency"),
  descriptive_summary(s1a, "SCR_amp", "SCR amplitude")
)

print(scr_descriptives)
write.csv(
  scr_descriptives,
  file.path(CFG$out_dir, "Supplementary_Table_S10_descriptives.csv"),
  row.names = FALSE
)

# Record R and package versions for reproducibility.
writeLines(
  capture.output(sessionInfo()),
  file.path(CFG$out_dir, "sessionInfo.txt")
)
