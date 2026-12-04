#' Predict Heart Disease
#'
#' Predicts heart disease using the trained six-feature
#' Random Forest classification model.
#'
#' @param newdata A non-empty data frame containing the six required
#'   input features:
#'   \describe{
#'     \item{Sex}{Categorical: F or M.}
#'     \item{ChestPainType}{Categorical: ASY, ATA, NAP, or TA.}
#'     \item{MaxHR}{Numeric, finite values.}
#'     \item{ExerciseAngina}{Categorical: N or Y.}
#'     \item{Oldpeak}{Numeric, finite values.}
#'     \item{ST_Slope}{Categorical: Down, Flat, or Up.}
#'   }
#'   All six columns must be present. Categorical values must match
#'   the accepted values listed above. Numeric values must be
#'   non-missing and finite. Additional columns are ignored.
#'
#' @details
#' The function automatically loads the trained Random Forest
#' model and its configuration from the package's extdata folder.
#'
#' The six required features are identified from the model
#' configuration. Additional columns in newdata are ignored.
#'
#' Categorical features must contain valid values matching
#' the factor levels used during model training. Numeric
#' features must contain finite, non-missing values.
#'
#' Predictions are classified using the probability threshold
#' stored in the model configuration.
#'
#' @return A data frame containing one column:
#'   `Predicted_Class`, which contains the predicted
#'   heart disease classification for each observation.
#'
#' @examples
#' # Load the bundled example dataset
#' example_file <- system.file(
#'   "extdata",
#'   "Heart_Disease_6_Feature_Example_200.csv",
#'   package = "HeartDiseaseRF"
#' )
#'
#' example_data <- utils::read.csv(example_file)
#'
#' # Predict heart disease
#' predictions <- predict_heart_disease(example_data)
#'
#' # View the first few predictions
#' head(predictions)
#'
#' @import randomForest
#' @export

predict_heart_disease <- function(newdata) {

  if (!requireNamespace("randomForest", quietly = TRUE)) {
    stop("Please install the randomForest package.")
  }

  if (!is.data.frame(newdata) || nrow(newdata) < 1) {
    stop("newdata must be a non-empty data.frame.")
  }

  model_file <- system.file(
    "extdata", "Heart_Disease_RF_Final_Model.rds",
    package = "HeartDiseaseRF"
  )

  config_file <- system.file(
    "extdata", "Model_Config.rds",
    package = "HeartDiseaseRF"
  )

  # Source-directory fallback for package development
  if (!nzchar(model_file)) {
    model_file <- file.path(
      "inst", "extdata", "Heart_Disease_RF_Final_Model.rds"
    )
    config_file <- file.path(
      "inst", "extdata", "Model_Config.rds"
    )
  }

  if (!file.exists(model_file) || !file.exists(config_file)) {
    stop("Model files not found.")
  }

  model <- readRDS(model_file)
  config <- readRDS(config_file)

  required <- config$selected_features

  if (length(required) != 6 || anyDuplicated(required)) {
    stop("Invalid six-feature model configuration.")
  }

  missing_columns <- setdiff(required, names(newdata))

  if (length(missing_columns)) {
    stop(
      "Missing columns: ",
      paste(missing_columns, collapse = ", ")
    )
  }

  x <- newdata[, required, drop = FALSE]
  factor_levels <- config$factor_levels

  for (nm in required) {

    value <- trimws(as.character(x[[nm]]))
    value[!is.na(value) & value == ""] <- NA_character_

    if (nm %in% names(factor_levels)) {

      invalid <- unique(
        value[!is.na(value) & !value %in% factor_levels[[nm]]]
      )

      if (length(invalid)) {
        stop("Invalid values in ", nm, ".")
      }

      if (anyNA(value)) {
        stop("Missing values in ", nm, ".")
      }

      x[[nm]] <- factor(
        value,
        levels = factor_levels[[nm]]
      )

    } else {

      number <- suppressWarnings(as.numeric(value))

      if (anyNA(number) || any(!is.finite(number))) {
        stop("Missing or invalid numeric values in ", nm, ".")
      }

      x[[nm]] <- number
    }
  }

  probability <- as.numeric(
    stats::predict(model, newdata = x, type = "prob")[
      , config$positive_class
    ]
  )

  prediction <- ifelse(
    probability >= config$threshold,
    config$positive_class,
    config$negative_class
  )

  data.frame(
    Predicted_Class = prediction
  )
}
