# Fit the published LDA once and save it for the app.
# Run from the project folder:  Rscript fit_model.R
#
# Data: data/burrows_training.csv = Script/Den2019Final.txt (the file that
# reproduces the paper), with rows dropped exactly as na.omit() did in the
# original script (missing values in any of the 10 candidate variables).
# n = 133 (NB 12, SB 87, WB 34), matching Table 4 of the paper.

library(MASS)
source("R/prep.R")

train <- read.csv("data/burrows_training.csv", stringsAsFactors = FALSE)
train$type <- factor(train$type, levels = c("NB", "SB", "WB"))
X <- prep_inputs(train)
fitdat <- cbind(type = train$type, X)

# Priors default to group proportions, as in the original script
model <- lda(type ~ pergrass2 + entrance2 + fanlength2 + percwd2 + tlit2 + tcan + tshrub,
             data = fitdat)

# ---- Reproduce the published results ---------------------------------------
resub <- predict(model)$class
cv    <- lda(type ~ pergrass2 + entrance2 + fanlength2 + percwd2 + tlit2 + tcan + tshrub,
             data = fitdat, CV = TRUE)$class

tab_resub <- table(Actual = train$type, Predicted = resub)
tab_cv    <- table(Actual = train$type, Predicted = cv)
print(tab_resub); print(tab_cv)

acc_resub <- mean(resub == train$type)
acc_cv    <- mean(cv == train$type)
prop_trace <- model$svd^2 / sum(model$svd^2)
cat(sprintf("Resubstitution %.1f%%, LOOCV %.1f%%, proportion of trace %s\n",
            100 * acc_resub, 100 * acc_cv, paste(round(prop_trace, 2), collapse = " / ")))

# Paper, Table 4: correct per class (NB, SB, WB)
stopifnot(
  nrow(train) == 133,
  all(diag(tab_resub) == c(7, 78, 17)),
  all(diag(tab_cv)    == c(7, 77, 15)),
  round(acc_resub, 2) == 0.77,
  round(acc_cv, 2)    == 0.74,
  all(round(prop_trace, 2) == c(0.67, 0.33))
)
cat("OK: model reproduces Symes et al. 2019 (Table 4, LDA proportions of trace).\n")

# ---- Save everything the app needs -------------------------------------------
train_scores <- data.frame(predict(model)$x, type = train$type)
train_ranges <- lapply(setNames(raw_vars$name, raw_vars$name), function(v) range(train[[v]]))

saveRDS(list(
  model        = model,
  train_scores = train_scores,
  train_ranges = train_ranges,
  accuracy     = list(resub = acc_resub, loocv = acc_cv,
                      tab_resub = tab_resub, tab_cv = tab_cv),
  n            = table(train$type),
  fitted_on    = Sys.Date(),
  r_version    = R.version.string
), "model.rds")
cat("Saved model.rds\n")
