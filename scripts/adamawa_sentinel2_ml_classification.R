# Adamawa State Sentinel-2 Land-Cover Classification
# Adapted from the supplied caret/raster tutorial.
# This is a reusable workflow template; it does not include reference samples.
# Prepare Samples_Adamawa.csv from independently interpreted reference points.

rm(list = ls(all.names = TRUE))
gc()
set.seed(20261209)

# ---------------------------- USER SETTINGS ----------------------------
study_name <- "Adamawa_State"
image_file <- "Adamawa_S2_2024_composite.tif"
samples_file <- "Samples_Adamawa.csv"
output_dir <- "outputs"
class_field <- "GrndTruth"
x_field <- "x"
y_field <- "y"

# Proposed working legend. Confirm/refine against the project's reference data.
class_legend <- data.frame(
  code = 1:6,
  class_name = c("Built-up", "Cropland", "Grassland_Shrubland",
                 "Forest_Woodland", "Water", "Bare_or_Sparse_Vegetation")
)

# ---------------------------- PACKAGES --------------------------------
required <- c("terra", "caret", "randomForest", "kernlab", "nnet", "readr")
missing <- required[!vapply(required, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) stop("Install packages first: ", paste(missing, collapse = ", "))
invisible(lapply(required, library, character.only = TRUE))
dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)

# ---------------------------- INPUT CHECKS -----------------------------
if (!file.exists(image_file)) stop("Sentinel-2 composite not found: ", image_file)
if (!file.exists(samples_file)) stop("Training CSV not found: ", samples_file)

s2 <- terra::rast(image_file)
if (terra::nlyr(s2) < 1 || is.na(terra::crs(s2)) || terra::crs(s2) == "")
  stop("Input raster must contain bands and have a defined CRS.")
if (is.null(names(s2)) || any(names(s2) == ""))
  names(s2) <- paste0("BAND_", seq_len(terra::nlyr(s2)))
if (anyDuplicated(names(s2))) stop("Raster band names must be unique.")

samples <- readr::read_csv(samples_file, show_col_types = FALSE)
needed <- c(class_field, x_field, y_field)
if (!all(needed %in% names(samples)))
  stop("CSV must contain columns: ", paste(needed, collapse = ", "))

samples[[class_field]] <- as.integer(as.character(samples[[class_field]]))
if (anyNA(samples[[class_field]]) ||
    !all(unique(samples[[class_field]]) %in% class_legend$code))
  stop("GrndTruth must contain integer codes 1-6 from class_legend.")

# CSV coordinates must already be expressed in the Sentinel-2 raster CRS.
pts <- terra::vect(samples, geom = c(x_field, y_field), crs = terra::crs(s2))
extracted <- terra::extract(s2, pts)
dat <- cbind(samples, extracted[, -1, drop = FALSE])
predictor_names <- names(s2)
dat <- dat[stats::complete.cases(dat[, predictor_names, drop = FALSE]), ]
dat <- dat[!is.na(dat[[class_field]]), ]
dat$Class <- factor(dat[[class_field]], levels = class_legend$code,
                    labels = class_legend$class_name)
dat <- dat[, c("Class", predictor_names), drop = FALSE]
dat <- dat[stats::complete.cases(dat), ]

class_counts <- table(dat$Class)
print(class_counts)
if (any(class_counts < 10))
  stop("Each class needs at least 10 valid samples; add/reference more samples.")

# ----------------------- STRATIFIED HOLDOUT ----------------------------
# Random stratified split. Spatial-block validation is preferable for final
# scientific reporting where spatial autocorrelation is expected.
train_idx <- caret::createDataPartition(dat$Class, p = 0.70, list = FALSE)
train_data <- dat[train_idx, , drop = FALSE]
test_data <- dat[-train_idx, , drop = FALSE]

ctrl <- caret::trainControl(method = "repeatedcv", number = 10, repeats = 5,
                            savePredictions = "final", allowParallel = FALSE)

# ----------------------- MODEL TRAINING --------------------------------
p <- length(predictor_names)
rf_grid <- expand.grid(mtry = unique(pmax(1, pmin(
  p, c(1, floor(sqrt(p)), floor(p / 2), p)
))))
set.seed(20261209)
rf_model <- caret::train(
  x = train_data[, predictor_names, drop = FALSE], y = train_data$Class,
  method = "rf", metric = "Accuracy", trControl = ctrl,
  tuneGrid = rf_grid, ntree = 500, importance = TRUE
)

svm_grid <- expand.grid(sigma = c(0.001, 0.01, 0.1), C = c(0.5, 1, 2, 4))
set.seed(20261209)
svm_model <- caret::train(
  x = train_data[, predictor_names, drop = FALSE], y = train_data$Class,
  method = "svmRadial", metric = "Accuracy", trControl = ctrl,
  tuneGrid = svm_grid, preProcess = c("center", "scale")
)

nnet_grid <- expand.grid(size = c(3, 5, 7), decay = c(0.001, 0.01, 0.1))
set.seed(20261209)
ann_model <- caret::train(
  x = train_data[, predictor_names, drop = FALSE], y = train_data$Class,
  method = "nnet", metric = "Accuracy", trControl = ctrl,
  tuneGrid = nnet_grid, preProcess = c("center", "scale"),
  trace = FALSE, maxit = 500, MaxNWts = 20000
)

models <- list(Random_Forest = rf_model, SVM_Radial = svm_model, ANN = ann_model)

# ----------------------- INDEPENDENT EVALUATION ------------------------
metric_rows <- list()
for (nm in names(models)) {
  pred <- predict(models[[nm]], newdata = test_data[, predictor_names, drop = FALSE])
  cm <- caret::confusionMatrix(data = pred, reference = test_data$Class)
  bc <- as.data.frame(cm$byClass)

  f1 <- 2 * bc$Sensitivity * bc$Pos.Pred.Value /
    (bc$Sensitivity + bc$Pos.Pred.Value)

  metric_rows[[nm]] <- data.frame(
    Model = nm,
    Overall_Accuracy = unname(cm$overall["Accuracy"]),
    Kappa = unname(cm$overall["Kappa"]),
    Mean_Recall = mean(bc$Sensitivity, na.rm = TRUE),
    Mean_Precision = mean(bc$Pos.Pred.Value, na.rm = TRUE),
    Mean_F1 = mean(f1, na.rm = TRUE)
  )
  write.csv(as.data.frame(cm$table),
            file.path(output_dir, paste0(nm, "_confusion_matrix.csv")))
  bc$Class <- rownames(bc)
  write.csv(bc, file.path(output_dir, paste0(nm, "_class_metrics.csv")),
            row.names = FALSE)
}

metrics <- do.call(rbind, metric_rows)
write.csv(metrics, file.path(output_dir, "model_comparison_metrics.csv"),
          row.names = FALSE)
print(metrics)

# ----------------------- RASTER PREDICTION -----------------------------
# Convert predicted factor labels to integer class codes for GeoTIFF output.
class_levels <- levels(dat$Class)
for (nm in names(models)) {
  pred_raster <- terra::predict(
    s2, models[[nm]],
    fun = function(model, data, ...) {
      as.integer(predict(model, newdata = as.data.frame(data), ...))
    },
    na.rm = TRUE,
    filename = file.path(output_dir, paste0(study_name, "_", nm, "_LULC.tif")),
    overwrite = TRUE
  )
  levels(pred_raster) <- data.frame(ID = seq_along(class_levels),
                                    Class = class_levels)
}

vi <- caret::varImp(rf_model, scale = TRUE)$importance
vi$Predictor <- rownames(vi)
write.csv(vi, file.path(output_dir, "random_forest_variable_importance.csv"),
          row.names = FALSE)
saveRDS(models, file.path(output_dir, "trained_models.rds"))
write.csv(class_legend, file.path(output_dir, "proposed_class_legend.csv"),
          row.names = FALSE)

cat("\nCompleted. Outputs saved in: ", normalizePath(output_dir), "\n")
cat("Before reporting results, verify class definitions, reference-sample quality,",
    "coordinate CRS, image date/cloud masking, and spatially independent validation.\n")
