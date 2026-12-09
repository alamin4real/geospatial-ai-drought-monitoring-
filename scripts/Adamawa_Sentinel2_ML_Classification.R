# Adamawa State Sentinel-2 Land-Cover Classification
# Adapted from the supplied caret-based machine-learning tutorial.
# Requires a Sentinel-2 composite GeoTIFF and independently labelled sample CSV.
# CSV fields: x, y, GrndTruth. Coordinates must be in the raster CRS.
# Proposed class codes are a working legend; verify against reference data.

rm(list = ls(all.names = TRUE))
gc()
set.seed(20261209)

study_name <- "Adamawa_State"
image_file <- "Adamawa_S2_2024_composite.tif"
samples_file <- "Samples_Adamawa.csv"
output_dir <- "outputs"
class_field <- "GrndTruth"
x_field <- "x"
y_field <- "y"

class_legend <- data.frame(
  code = 1:6,
  class_name = c("Built-up", "Cropland", "Grassland_Shrubland",
                 "Forest_Woodland", "Water", "Bare_or_Sparse_Vegetation")
)

required <- c("terra", "caret", "randomForest", "kernlab", "nnet", "readr")
missing <- required[!vapply(required, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) stop("Install packages: ", paste(missing, collapse = ", "))
invisible(lapply(required, library, character.only = TRUE))
dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)

if (!file.exists(image_file)) stop("Missing raster: ", image_file)
if (!file.exists(samples_file)) stop("Missing sample CSV: ", samples_file)
s2 <- terra::rast(image_file)
if (is.na(terra::crs(s2)) || terra::crs(s2) == "") stop("Raster CRS is undefined.")
if (is.null(names(s2)) || any(names(s2) == "")) names(s2) <- paste0("BAND_", seq_len(terra::nlyr(s2)))
if (anyDuplicated(names(s2))) stop("Raster band names must be unique.")

samples <- readr::read_csv(samples_file, show_col_types = FALSE)
needed <- c(class_field, x_field, y_field)
if (!all(needed %in% names(samples))) stop("CSV must contain: ", paste(needed, collapse = ", "))
samples[[class_field]] <- as.integer(as.character(samples[[class_field]]))
if (anyNA(samples[[class_field]]) || !all(unique(samples[[class_field]]) %in% class_legend$code)) {
  stop("GrndTruth must contain integer codes 1-6; edit class_legend if needed.")
}

# CSV coordinates must already be expressed in the raster CRS.
points <- terra::vect(samples, geom = c(x_field, y_field), crs = terra::crs(s2))
extracted <- terra::extract(s2, points)
predictors <- names(s2)
dat <- cbind(samples, extracted[, -1, drop = FALSE])
dat <- dat[stats::complete.cases(dat[, predictors, drop = FALSE]), ]
dat$Class <- factor(dat[[class_field]], levels = class_legend$code,
                    labels = class_legend$class_name)
dat <- dat[!is.na(dat$Class), c("Class", predictors), drop = FALSE]
dat <- dat[stats::complete.cases(dat), ]
counts <- table(dat$Class)
print(counts)
if (any(counts < 10)) stop("At least 10 valid samples per class are required.")

# Stratified 70:30 holdout. Spatial-block validation is recommended for final
# research reporting to reduce optimistic accuracy from spatial dependence.
set.seed(20261209)
idx <- caret::createDataPartition(dat$Class, p = 0.70, list = FALSE)
train_data <- dat[idx, , drop = FALSE]
test_data <- dat[-idx, , drop = FALSE]
ctrl <- caret::trainControl(method = "repeatedcv", number = 10, repeats = 5,
                            savePredictions = "final", allowParallel = FALSE)

# Random Forest
p <- length(predictors)
rf_grid <- expand.grid(mtry = sort(unique(pmax(1, pmin(p, c(1, floor(sqrt(p)), floor(p/2), p))))))
set.seed(20261209)
rf_model <- caret::train(
  x = train_data[, predictors, drop = FALSE], y = train_data$Class,
  method = "rf", metric = "Accuracy", trControl = ctrl,
  tuneGrid = rf_grid, ntree = 500, importance = TRUE
)

# Support Vector Machine (radial)
svm_grid <- expand.grid(sigma = c(0.001, 0.01, 0.1), C = c(0.5, 1, 2, 4))
set.seed(20261209)
svm_model <- caret::train(
  x = train_data[, predictors, drop = FALSE], y = train_data$Class,
  method = "svmRadial", metric = "Accuracy", trControl = ctrl,
  tuneGrid = svm_grid, preProcess = c("center", "scale")
)

# Artificial Neural Network
ann_grid <- expand.grid(size = c(3, 5, 7), decay = c(0.001, 0.01, 0.1))
set.seed(20261209)
ann_model <- caret::train(
  x = train_data[, predictors, drop = FALSE], y = train_data$Class,
  method = "nnet", metric = "Accuracy", trControl = ctrl,
  tuneGrid = ann_grid, preProcess = c("center", "scale"),
  trace = FALSE, maxit = 500, MaxNWts = 20000
)
models <- list(Random_Forest = rf_model, SVM_Radial = svm_model, ANN = ann_model)

# Independent evaluation
metric_list <- list()
for (nm in names(models)) {
  predicted <- predict(models[[nm]], newdata = test_data[, predictors, drop = FALSE])
  cm <- caret::confusionMatrix(data = predicted, reference = test_data$Class)
  bc <- as.data.frame(cm$byClass)
  f1 <- 2 * bc$Sensitivity * bc$Pos.Pred.Value /
    (bc$Sensitivity + bc$Pos.Pred.Value)
  metric_list[[nm]] <- data.frame(
    Model = nm, Overall_Accuracy = unname(cm$overall["Accuracy"]),
    Kappa = unname(cm$overall["Kappa"]),
    Mean_Recall = mean(bc$Sensitivity, na.rm = TRUE),
    Mean_Precision = mean(bc$Pos.Pred.Value, na.rm = TRUE),
    Mean_F1 = mean(f1, na.rm = TRUE)
  )
  write.csv(as.data.frame(cm$table),
            file.path(output_dir, paste0(nm, "_confusion_matrix.csv")))
  bc$Class <- rownames(bc)
  write.csv(bc, file.path(output_dir, paste0(nm, "_class_metrics.csv")), row.names = FALSE)
}
metrics <- do.call(rbind, metric_list)
write.csv(metrics, file.path(output_dir, "model_comparison_metrics.csv"), row.names = FALSE)
print(metrics)

# Full-scene classification: output raster cell values are class labels.
for (nm in names(models)) {
  terra::predict(
    s2, models[[nm]],
    fun = function(model, data, ...) predict(model, newdata = data, ...),
    na.rm = TRUE, type = "raw",
    filename = file.path(output_dir, paste0(study_name, "_", nm, "_LULC.tif")),
    overwrite = TRUE
  )
}
importance <- caret::varImp(rf_model, scale = TRUE)$importance
importance$Predictor <- rownames(importance)
write.csv(importance, file.path(output_dir, "RF_variable_importance.csv"), row.names = FALSE)
write.csv(class_legend, file.path(output_dir, "proposed_class_legend.csv"), row.names = FALSE)
saveRDS(models, file.path(output_dir, "trained_models.rds"))

cat("\nFinished. Outputs saved in: ", normalizePath(output_dir), "\n")
cat("No model accuracy is asserted until run with verified Adamawa reference samples.\n")
