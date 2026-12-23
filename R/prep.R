# Shared helpers: used by fit_model.R, app.R and tests/validate.R so the
# transformations are defined in exactly one place.
#
# Transformations reproduce DenAnalysis_March2019-final-v3.R (lines 1756-1769),
# the script behind Symes et al. 2019, Wildlife Biology wlb.00528.

# Raw field variables, in the order users enter them
raw_vars <- data.frame(
  name  = c("pergrass", "entrance", "fanlength", "percwd", "perlit", "percan", "pershrub"),
  label = c("Grass cover", "Number of entrances", "Max. soil fan length",
            "Coarse woody debris cover", "Litter cover", "Canopy cover", "Shrub cover"),
  units = c("%", "count", "cm", "%", "%", "%", "%"),
  help  = c(
    "Visual estimate (±5%) of grass cover within 2 m of the main entrance.",
    "Count of all entrances belonging to the burrow.",
    "Maximum length of the soil fan (spoil) at the main entrance.",
    "Visual estimate (±5%) of coarse woody debris (>10 cm diameter) within 2 m of the main entrance.",
    "Visual estimate (±5%) of litter cover within 2 m of the main entrance.",
    "Visual estimate (±5%) of canopy cover within 2 m of the main entrance.",
    "Visual estimate (±5%) of shrub cover within 2 m of the main entrance."
  ),
  hard_min = c(0, 1, 0, 0, 0, 0, 0),
  hard_max = c(100, Inf, Inf, 100, 100, 100, 100),
  stringsAsFactors = FALSE
)

class_labels <- c(NB = "Natal burrow", SB = "Summer burrow", WB = "Winter burrow")

# Transform raw field measurements into the model's predictor scale
prep_inputs <- function(df) {
  data.frame(
    pergrass2  = df$pergrass / 100,
    entrance2  = df$entrance / 10,
    fanlength2 = df$fanlength / 1000,
    percwd2    = df$percwd / 100,
    tlit2      = log(df$perlit + 1) / 10,
    tcan       = asin(sqrt(df$percan / 100)),
    tshrub     = asin(sqrt(df$pershrub / 100))
  )
}

# Check raw inputs. Returns a list of character vectors:
#   errors   - values that cannot be used (blank, impossible)
#   warnings - values outside the range of the training data (extrapolation)
check_inputs <- function(row, train_ranges) {
  errors <- character(0); warns <- character(0)
  for (i in seq_len(nrow(raw_vars))) {
    v <- raw_vars$name[i]; lab <- raw_vars$label[i]; x <- row[[v]]
    if (is.null(x) || length(x) == 0 || is.na(x)) {
      errors <- c(errors, sprintf("%s is missing.", lab)); next
    }
    if (x < raw_vars$hard_min[i] || x > raw_vars$hard_max[i]) {
      errors <- c(errors, sprintf("%s = %s is not a possible value.", lab, x)); next
    }
    r <- train_ranges[[v]]
    if (x < r[1] || x > r[2]) {
      warns <- c(warns, sprintf("%s = %s is outside the study data (%s–%s %s); treat the result with extra caution.",
                                lab, x, r[1], r[2], raw_vars$units[i]))
    }
  }
  list(errors = errors, warnings = warns)
}
