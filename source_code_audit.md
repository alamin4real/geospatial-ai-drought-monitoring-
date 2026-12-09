# Source-code audit and separation of portfolio projects

## Adamawa historical drought notebook

The supplied notebook is a 99-cell Colab workflow. Its authored cell sequence and code are retained in the repository notebook; outputs and execution counters were cleared for a cleaner public source file. It contains repeated iterations, diagnostic cells and multiple numbered-cell sequences. It has not been executed end-to-end in this packaging step. Review and test the notebook in a fresh Colab runtime before describing it as fully reproducible.

The notebook's own opening statement is important: it uses an existing verified Earth Engine boundary and does not assess positional accuracy, compare alternative boundaries or select a boundary. It is therefore documented here as historical drought characterisation, not the boundary positional-accuracy objective.

## SHAP / landslide notebook — separate project

The supplied `SHAP_model.ipynb` is a landslide-susceptibility workflow using terrain, lithology, land cover, population, rainfall, SPI and related raster predictors. It is not a drought-forecasting notebook. Review identified issues to resolve before public release:

- An early extraction cell converts sample coordinates to the raster grid without transforming WGS84 longitude/latitude to the raster CRS; a later cell contains a corrected transformation pattern. Remove or clearly supersede the earlier extraction cell.
- A duplicate model-training cell performs a second split without stratification and overwrites the prior model.
- SHAP is calculated on the full sample feature matrix rather than being clearly restricted to a held-out evaluation set.
- Raster predictors are all resampled with bilinear interpolation, which is inappropriate for categorical layers such as land cover or lithology; use a resampling method appropriate to each variable.
- Raster NoData/masks and class-code conventions need explicit handling before full-grid prediction and GeoTIFF export.
- The coordinate labels in the prediction CSV should reflect the raster CRS unless coordinates are transformed back to longitude/latitude.

Keep this notebook in a separate repository after correction and validation.

## Sentinel-2 R machine-learning script — attribution required

The supplied `MachineLearningScript.r` identifies itself as an exercise/tutorial by **Abdulhakim M. Abdi** and references Abdi (2020), DOI `10.1080/15481603.2019.1650447`. It uses caret with neural network, Random Forest and radial SVM classifiers, repeated cross-validation, raster prediction and confusion-matrix assessment. It contains a local Windows working-directory path and expects tutorial files such as `S2StackSmall.tif` and `Samples.csv`, which were not supplied. Do not present this script as wholly original work. Any adapted version must preserve attribution, comply with the source's reuse terms and document your own modifications.

## Scope of this repository

This first repository includes only the Adamawa historical drought workflow and its documentation. The landslide SHAP workflow and attributed Sentinel-2 R tutorial are intentionally excluded to avoid conflating research applications or provenance.
