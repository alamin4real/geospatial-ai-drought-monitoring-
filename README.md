# Geospatial AI for Drought Monitoring in Adamawa State, Nigeria

A research portfolio documenting an Earth Engine and Python workflow for monthly climate and Earth-observation data processing, LGA-level historical drought characterisation, drought-index analysis and supporting diagnostics across Adamawa State, Nigeria.

## Research scope

The original notebook is preserved at the repository root. It documents an existing 21-LGA boundary workflow and historical drought characterisation. It does **not** establish completion of the separate LGA-boundary positional-accuracy assessment or a three-month-ahead AI forecasting model.

## Repository layout

- `adamawa_historical_drought_characterisation_workflow.ipynb` — original Colab research notebook, retained as supplied.
- `methodology_and_data.md` — dataset inventory, temporal coverage and processing sequence.
- `quality_control_and_reproducibility.md` — scientific and data quality-control checklist.
- `source_code_audit.md` — provenance, technical audit and Version 2 change log.
- `scripts/validate_exports.py` — structural checks for the six monthly Earth Engine CSV exports.
- `tests/test_validate_exports.py` — synthetic unit tests for the validator.
- `docs/version2_validation.md` — how to run the validation layer and interpret its results.
- `requirements.txt` — Python environment baseline.

## Data inputs documented in the notebook

| Dataset | Earth Engine collection | Role |
|---|---|---|
| CHIRPS daily | `UCSB-CHG/CHIRPS/DAILY` | Monthly precipitation |
| ERA5-Land monthly aggregated | `ECMWF/ERA5_LAND/MONTHLY_AGGR` | Meteorological variables for water-balance/PET processing |
| MODIS vegetation indices | `MODIS/061/MOD13Q1` | EVI |
| MODIS land-surface temperature | `MODIS/061/MOD11A2` | Daytime LST |
| GLDAS Noah | Identifier defined in notebook | Soil-moisture inputs |
| SRTM | `USGS/SRTMGL1_003` | Elevation ancillary input |

The climate workflow is configured for January 1985–September 2026, while MODIS and GLDAS begin around 2000. Later notebook cells contain some August 2026 labels; actual date coverage must be verified from exported tables before reporting the final period.

## Structural validation

Install dependencies:

```bash
pip install -r requirements.txt
```

Run the six-export structural validator against the Google Drive export folder:

```bash
python scripts/validate_exports.py /path/to/Adamawa_Objective1
```

Run its synthetic unit tests:

```bash
python -m unittest discover -s tests -v
```

These checks validate table structure, not scientific correctness. A passing test suite does not mean the Earth Engine exports or drought indices have been validated.

## Reproducibility requirements

A fresh end-to-end run requires an Earth Engine account, an authorised 21-LGA boundary asset, Google Drive access and the relevant Python environment. Replace private project and asset placeholders locally. Never commit credentials or private data.

Before using results in a thesis or publication, complete the checks in `quality_control_and_reproducibility.md` and `docs/version2_validation.md`, including units, monthly continuity, PET verification, SPI/SPEI distribution fitting, missing-data handling, statistical assumptions and spatial validation.

## Author

Aminu Abdulwahab  
Department of Surveying and Geoinformatics, Federal Polytechnic Mubi, Nigeria

- GitHub: https://github.com/alamin4real
- ORCID: https://orcid.org/0000-0001-8387-0906
