# Source-code audit and Version 2 change log

## Scope of the supplied notebook

The original file `adamawa_historical_drought_characterisation_workflow.ipynb` is preserved unchanged. It contains 99 cells, with an initial Earth Engine export and local-analysis workflow followed by additional historical drought analysis and diagnostic cells. The sequence includes multiple numbered-cell series; users should inspect execution order and variable dependencies in a fresh runtime.

The initial workflow configures CHIRPS and ERA5-Land from January 1985 to an exclusive end date of 1 October 2026 (intended through September 2026), while MODIS begins in March 2000 and GLDAS in January 2000. Later appended analysis cells include labels and summaries referring to January 1985–August 2026. These different endpoints must be reconciled against the actual input data and final tables before publication. Do not describe the dataset as uniformly complete through September 2026 without checking.

The initial workflow uses an existing verified 21-LGA Earth Engine boundary. It does not assess positional accuracy, compare alternative boundary datasets or select a boundary. That objective is outside the scope of this notebook.

## Specific technical points requiring verification

1. **SPEI implementation and provenance:** the opening workflow contains a Python three-parameter log-logistic PWM implementation, while later cells refer to R-calculated 12-month indices and subsequent diagnostic fitting. Establish one documented authoritative method per scale and preserve the code, package versions, reference period and fit diagnostics used to produce final indices.
2. **Temporal completeness:** rolling accumulations and calendar-month fitting must not silently bridge missing months. Confirm a complete monthly index per LGA before computing accumulations.
3. **Trend inference:** the initial MK/Sen screening explicitly warns that autocorrelation-corrected or seasonal inference is needed before thesis-level significance claims. Later trend outputs must document the exact method used.
4. **PET:** independently verify all FAO-56 Penman–Monteith inputs, units, monthly aggregation and wind-height adjustment. A code implementation is not validation of the resulting PET series.
5. **Export metadata:** the ERA5-Land collection is constructed separately from the helper that sets `source_image_count`; confirm the exported ERA5 table's metadata and observation completeness.
6. **Boundary asset:** private Earth Engine project and asset placeholders must be replaced locally with authorised identifiers. Do not commit credentials or private asset data.
7. **Spatial outputs:** validate CRS, geometries, LGA identifier matching, map projection and classification rules against the actual boundary and outputs.

## Version 2 additions

- `scripts/validate_exports.py`: structural validation for the six monthly CSV exports.
- `tests/test_validate_exports.py`: synthetic unit tests for valid 21-LGA panels, duplicate LGA-month keys and missing LGAs.
- `docs/version2_validation.md`: execution instructions and validation scope.
- `requirements.txt`: Python package environment baseline.

The synthetic unit tests do not execute Google Earth Engine, validate the user's exported data or certify scientific results. End-to-end execution still requires the author's Earth Engine project, authorised boundary asset, Drive access and actual exported CSVs.

## Other research assets

The separate landslide-SHAP notebook and the Sentinel-2 R tutorial are not included in this repository. The latter identifies Abdulhakim M. Abdi as its author and should retain attribution if adapted. Do not conflate either project with the Adamawa drought workflow.
