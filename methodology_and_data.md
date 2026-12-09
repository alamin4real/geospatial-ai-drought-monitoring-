# Methodology and data inventory

## 1. Study unit and boundary

The notebook uses the existing Earth Engine FeatureCollection asset the author's existing verified 21-LGA Earth Engine FeatureCollection asset and checks that it contains 21 features. It identifies LGA name and code fields from a list of candidate property names and assigns a stable internal `LGA_ID`. The notebook explicitly excludes boundary positional-accuracy assessment and comparison of alternative boundary sources.

## 2. Input datasets named in the workflow

| Dataset | Collection / product identifier in notebook | Role | Temporal note |
|---|---|---|---|
| CHIRPS daily precipitation | `UCSB-CHG/CHIRPS/DAILY` | Monthly precipitation total | Configured from Jan 1985 |
| ERA5-Land monthly aggregated | `ECMWF/ERA5_LAND/MONTHLY_AGGR` | Temperature, dew point, wind, pressure and radiation variables | Configured from Jan 1985 |
| MODIS vegetation indices | `MODIS/061/MOD13Q1` | EVI; SummaryQA values 0–1 retained and scale factor 0.0001 applied | Configured from Mar 2000 |
| MODIS land surface temperature | `MODIS/061/MOD11A2` | Daytime LST; QC_Day mandatory QA bits filtered, scale 0.02 and converted to Celsius | Configured from Mar 2000 |
| GLDAS Noah | Collection identifier is defined in the notebook's source cell | Soil moisture | Configured from Jan 2000 |
| SRTM | `USGS/SRTMGL1_003` | Elevation input for PET-related calculations | Static ancillary surface |

The notebook's export scales are configured separately for CHIRPS, ERA5-Land, EVI, LST and GLDAS. These are processing scales, not a claim that the native spatial resolutions of the products are identical.

## 3. Processing sequence

1. Authenticate and initialise Earth Engine.
2. Inspect and tag the existing 21-LGA boundary collection.
3. Construct monthly composites and monthly LGA zonal summaries.
4. Export the six source tables to Google Drive.
5. Load and validate the exported tables, including required identifiers, dates, duplicate LGA-month records and LGA counts.
6. Merge source tables by `LGA_ID` and date.
7. Derive meteorological variables and FAO-56 Penman–Monteith PET inputs as implemented in the notebook.
8. Calculate SPI and SPEI at multiple accumulation scales, and derive vegetation/temperature/soil-moisture indicators.
9. Summarise drought classes, events, seasons, trends and associations.
10. Export analytical tables, maps, plots and workbooks.

## 4. Temporal coverage

The climate end date is configured as `2026-10-01` exclusive, so the climate series is intended to end in September 2026. The workflow explicitly starts MODIS in March 2000 and GLDAS in January 2000. Any integrated analysis must report indicator-specific coverage and missingness rather than imply that every indicator spans 1985–2026.

## 5. What this project does not establish

The uploaded notebook does not establish that the alternative-boundary positional accuracy objective has been completed. It also does not contain a completed three-month-ahead AI forecasting pipeline. Those should be represented as separate research objectives or future extensions, not as outputs of this workflow.
