# Check that the saved model gives the expected prediction for every study burrow.
# Run from the project folder after fit_model.R:  Rscript tests/validate.R
#
# known_cases.csv holds each training burrow's class and posterior probabilities,
# computed independently (outside R) with the same LDA formula MASS uses
# (pooled covariance, priors = group proportions).

library(MASS)
source("R/prep.R")
fit <- readRDS("model.rds")
kc  <- read.csv("tests/known_cases.csv", stringsAsFactors = FALSE)

p <- predict(fit$model, newdata = prep_inputs(kc))

class_ok <- as.character(p$class) == kc$expected_class
max_diff <- max(abs(p$posterior[, c("NB", "SB", "WB")] -
                    as.matrix(kc[, c("expected_post_NB", "expected_post_SB", "expected_post_WB")])))

cat(sprintf("Classes matching: %d / %d\n", sum(class_ok), nrow(kc)))
cat(sprintf("Largest posterior difference: %.2e\n", max_diff))
if (!all(class_ok)) print(kc[!class_ok, c("id", "type", "expected_class")])

# Input checks behave
stopifnot(length(check_inputs(list(pergrass = NA, entrance = 2, fanlength = 100, percwd = 0,
                                   perlit = 5, percan = 0, pershrub = 0), fit$train_ranges)$errors) == 1)
stopifnot(length(check_inputs(list(pergrass = 50, entrance = 2, fanlength = 900, percwd = 0,
                                   perlit = 5, percan = 0, pershrub = 0), fit$train_ranges)$warnings) == 1)

stopifnot(all(class_ok), max_diff < 1e-4)
cat("OK: app predictions reproduce the published model for all study burrows.\n")
