# Geospatial AI for Drought Monitoring in Adamawa State, Nigeria

A research workflow for integrating satellite observations and climate reanalysis with geospatial analysis to characterise historical drought conditions across the 21 Local Government Areas (LGAs) of Adamawa State, Nigeria.

## Project scope

This repository documents an existing Google Earth Engine and Google Colab workflow for monthly climate and Earth-observation data processing, LGA-level summaries, drought-index calculation, trend analysis and visualisation.

**This release documents historical drought characterisation. It does not claim to complete the separate LGA-boundary positional-accuracy assessment or a three-month-ahead AI forecasting model.**

## Data sources documented in the workflow

| Dataset | Earth Engine collection / product | Role |
|---|---|---|
| CHIRPS daily precipitation | `UCSB-CHG/CHIRPS/DAILY` | Monthly precipitation |
| ERA5-Land monthly aggregated | `ECMWF/ERA5_LAND/MONTHLY_AGGR` | Meteorological variables used in water-balance/PET processing |
| MODIS vegetation indices | `MODIS/061/MOD13Q1` | EVI |
| MODIS land-surface temperature | `MODIS/061/MOD11A2` | Daytime LST |
| GLDAS Noah | Collection identifier specified in notebook | Soil-moisture input |
| SRTM | `USGS/SRTMGL1_003` | Elevation ancillary input |

The climate workflow is configured from January 1985 to an exclusive end date of 1 October 2026 (intended through September 2026). MODIS inputs begin in March 2000 and GLDAS begins in January 2000. Consequently, indicators do not all share the same temporal coverage. Consult [methodology_and_data.md](methodology_and_data.md) for details.

## Workflow

1. Initialise Google Earth Engine.
2. Load and inspect the existing 21-LGA boundary FeatureCollection.
3. Build monthly source composites and LGA-level zonal summaries.
4. Export source tables and validate identifiers, dates, duplicates and LGA coverage.
5. Integrate source tables by LGA and month.
6. Derive meteorological variables and PET inputs as implemented in the notebook.
7. Calculate SPI/SPEI and satellite-derived vegetation, temperature and soil-moisture indicators.
8. Summarise drought classes, events, seasonal behaviour, trends and associations.
9. Export analytical tables, maps and visualisations.

## Repository contents

- `adamawa_historical_drought_characterisation_*.ipynb` — Colab workflow supplied for this project.
- `methodology_and_data.md` — data inventory, processing sequence and temporal coverage.
- `quality_control_and_reproducibility.md` — checks required before interpreting or publishing outputs.
- `source_code_audit.md` — scope, provenance and audit notes for the supplied research scripts.
- `.gitignore` — excludes local datasets, credentials and temporary files.

## Reproducibility and limitations

The notebook has not been independently executed end-to-end as part of this repository packaging. A working Earth Engine account, access to the relevant boundary asset, Google Drive export access and a compatible Colab/Python environment are required. Replace any private asset identifiers locally; do not publish credentials or private datasets.

Before using results in a thesis or paper, complete the checks in [quality_control_and_reproducibility.md](quality_control_and_reproducibility.md), including data completeness, units, PET calculations, SPI/SPEI fitting diagnostics, missing-month treatment, statistical assumptions and spatial validation.

## Research integrity and attribution

The repository's [source-code audit](source_code_audit.md) distinguishes the Adamawa drought workflow from a separate landslide-SHAP notebook and an attributed Sentinel-2 R tutorial. Those separate materials are not represented here as original drought code.

## Author

Aminu Abdulwahab  
Department of Surveying and Geoinformatics, Federal Polytechnic Mubi, Nigeria

- GitHub: https://github.com/alamin4real
- ORCID: https://orcid.org/0000-0001-8387-0906
