HeartDiseaseRF
================

# HeartDiseaseRF

## 1. Project Overview

HeartDiseaseRF is an R package developed for heart disease prediction
using a Random Forest classification model.

The package provides a simple prediction function that accepts a data
frame containing patient-related features and returns predicted heart
disease classifications.

The main objective is to make the trained machine learning model
accessible through a reusable and easy-to-use R function.

## 2. Model Overview

The package uses a trained Random Forest classifier based on six
selected features:

- Sex
- ChestPainType
- MaxHR
- ExerciseAngina
- Oldpeak
- ST_Slope

The six features were selected using Random Forest-based Recursive
Feature Elimination (RF-RFE).

The model consists of 500 decision trees.

The prediction function uses the probability threshold stored in the
model configuration (0.5628) to determine the final classification.

The model and its configuration are included in the package, so users do
not need to train the model again.

## 3. Installation

The package can be installed directly from GitHub using `remotes`.

``` r
install.packages("remotes")

remotes::install_github(
  "shijinyao24-eng/HeartDiseaseRF"
)
```

## 4. Required Input Features

The prediction function requires a data frame containing the following
six features.

| Feature        | Data Type   | Accepted Values   |
|----------------|-------------|-------------------|
| Sex            | Categorical | F, M              |
| ChestPainType  | Categorical | ASY, ATA, NAP, TA |
| MaxHR          | Numeric     | Numeric values    |
| ExerciseAngina | Categorical | N, Y              |
| Oldpeak        | Numeric     | Numeric values    |
| ST_Slope       | Categorical | Down, Flat, Up    |

All six columns must be present.

Categorical values must match the levels used during model training.
Missing or invalid values are not accepted.

Additional columns are ignored by the prediction function.

## 5. Usage Example

The package includes a sample dataset containing 200 observations and
the six required features.

Load the example dataset:

``` r
example_file <- system.file(
  "extdata",
  "Heart_Disease_6_Feature_Example_200.csv",
  package = "HeartDiseaseRF"
)

example_data <- read.csv(example_file)
```

Generate predictions:

``` r
predictions <- predict_heart_disease(example_data)
```

View the results:

``` r
head(predictions)
```

Users can also provide their own data frame as long as it contains the
six required features.

## 6. Output Description

The `predict_heart_disease()` function returns a data frame containing
one column.

| Output          | Description                                           |
|-----------------|-------------------------------------------------------|
| Predicted_Class | Predicted classification: Heart Disease or No Disease |

The classification is determined using the model’s predefined
probability threshold of 0.5628. The predicted probability is used
internally to determine the classification and is not included in the
returned output.

## 7. Model Performance

The model was evaluated using a stratified 70:30 training and testing
split.

The dataset contained 918 observations:

- Training set: 642 observations
- Testing set: 276 observations

The final model was evaluated using ROC and Precision-Recall curves to
assess its classification performance.

### ROC Curve

<figure>
<img src="figures/test_roc_curve.png" alt="Test ROC Curve" />
<figcaption aria-hidden="true">Test ROC Curve</figcaption>
</figure>

### Precision-Recall Curve

<figure>
<img src="figures/test_pr_curve.png"
alt="Test Precision-Recall Curve" />
<figcaption aria-hidden="true">Test Precision-Recall Curve</figcaption>
</figure>

## 8. Limitations

This package is intended for educational and machine learning
demonstration purposes.

The predictions are based on the features and patterns learned from the
training dataset. Model performance may vary across different
populations and datasets.

The model is not a clinically validated diagnostic system and should not
replace professional medical assessment.
