# clean console, remove variables and close plots
cat("\014")
rm(list=ls())
while (!is.null(dev.list())){
  dev.off()
}
options(device = "windows") # plots in pop up windows

# ============================== Import libraries ==============================

library(lme4)
library(Rcpp)
library("readxl")

# ================================ Import data =================================

# tab separated values with a header 
data = read_excel("F:/ACCsubregions_data/results/ACC subregions Yale atlas/mixed_model_acc_subregions_new.xlsx")

# ============================ Linear mixed models =============================

acc.model <- lmer(sc ~ Condition + VOI + Performance*Condition +
                    Performance*VOI + Condition*VOI + 
                    Performance*VOI*Condition +
                    (1 | Participant), 
                  data = data, REML = FALSE)

# ============================== LMM assumptions ===============================

# Linearity and homoskedasticity
x11()
plot(fitted(acc.model),residuals(acc.model))
# Normality	of	residuals
x11()
hist(residuals(acc.model))
x11()
qqnorm(residuals(acc.model))
influential_points = dfbeta(acc.model)

