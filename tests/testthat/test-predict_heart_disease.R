############################################################
# Tests for predict_heart_disease()
############################################################

# Load example data bundled with the package
example_file <- system.file(
  "extdata",
  "Heart_Disease_6_Feature_Example_200.csv",
  package = "HeartDiseaseRF"
)

example_data <- utils::read.csv(
  example_file,
  stringsAsFactors = FALSE
)

# Load model configuration
config_file <- system.file(
  "extdata",
  "Model_Config.rds",
  package = "HeartDiseaseRF"
)

model_config <- readRDS(config_file)

# Load trained model
model_file <- system.file(
  "extdata",
  "Heart_Disease_RF_Final_Model.rds",
  package = "HeartDiseaseRF"
)

model <- readRDS(model_file)


############################################################
# Test 1: Successful prediction
############################################################

test_that("prediction works with valid input data", {

  result <- predict_heart_disease(example_data)

  expect_s3_class(result, "data.frame")

  expect_equal(
    nrow(result),
    nrow(example_data)
  )
})


############################################################
# Test 2: Correct output columns
############################################################

test_that("prediction returns only predicted classes", {

  result <- predict_heart_disease(example_data)

  expect_named(
    result,
    "Predicted_Class"
  )

  expect_type(
    result$Predicted_Class,
    "character"
  )
})

############################################################
# Test 3: Valid predicted class labels
############################################################

test_that("predicted classes contain valid labels", {

  result <- predict_heart_disease(example_data)

  valid_classes <- c(
    model_config$positive_class,
    model_config$negative_class
  )

  expect_true(
    all(result$Predicted_Class %in% valid_classes)
  )
})

############################################################
# Test 4: Classification follows the saved threshold
############################################################

test_that("predicted classes follow the configured threshold", {

  result <- predict_heart_disease(example_data)

  x <- example_data[
    , model_config$selected_features,
    drop = FALSE
  ]

  for (nm in model_config$selected_features) {

    if (nm %in% names(model_config$factor_levels)) {

      x[[nm]] <- factor(
        trimws(as.character(x[[nm]])),
        levels = model_config$factor_levels[[nm]]
      )

    } else {

      x[[nm]] <- as.numeric(x[[nm]])

    }
  }

  probability <- as.numeric(
    stats::predict(
      model,
      newdata = x,
      type = "prob"
    )[, model_config$positive_class]
  )

  expected_class <- ifelse(
    probability >= model_config$threshold,
    model_config$positive_class,
    model_config$negative_class
  )

  expect_identical(
    result$Predicted_Class,
    expected_class
  )
})


############################################################
# Test 5: Missing feature columns
############################################################

test_that("missing input columns produce an error", {

  incomplete_data <- example_data[
    , setdiff(names(example_data), "Sex"),
    drop = FALSE
  ]

  expect_error(
    predict_heart_disease(incomplete_data),
    "Missing columns: Sex"
  )
})


############################################################
# Test 6: Invalid categorical values
############################################################

test_that("invalid categorical values produce an error", {

  invalid_data <- example_data

  invalid_data$ChestPainType[1] <- "INVALID"

  expect_error(
    predict_heart_disease(invalid_data),
    "Invalid values in ChestPainType"
  )
})


############################################################
# Test 7: Missing values
############################################################

test_that("missing values produce an error", {

  missing_factor_data <- example_data
  missing_factor_data$Sex[1] <- NA_character_

  expect_error(
    predict_heart_disease(missing_factor_data),
    "Missing values in Sex"
  )

  missing_numeric_data <- example_data
  missing_numeric_data$MaxHR[1] <- NA_real_

  expect_error(
    predict_heart_disease(missing_numeric_data),
    "Missing or invalid numeric values in MaxHR"
  )
})


############################################################
# Test 8: Invalid numeric values
############################################################

test_that("invalid numeric values produce an error", {

  invalid_numeric_data <- example_data

  invalid_numeric_data$MaxHR <- as.character(
    invalid_numeric_data$MaxHR
  )

  invalid_numeric_data$MaxHR[1] <- "invalid"

  expect_error(
    predict_heart_disease(invalid_numeric_data),
    "Missing or invalid numeric values in MaxHR"
  )
})


############################################################
# Test 9: Empty input data
############################################################

test_that("empty input data produces an error", {

  empty_data <- example_data[0, ]

  expect_error(
    predict_heart_disease(empty_data),
    "non-empty data.frame"
  )
})

############################################################
# Test 10: Non-data.frame input
############################################################

test_that("non-data.frame input produces an error", {

  expect_error(
    predict_heart_disease(as.matrix(example_data)),
    "non-empty data.frame"
  )
})
