# Quality-control and reproducibility checklist

The notebook itself states that outputs are not scientifically validated until its quality-control steps are completed. Before using any generated table, map or statistic in a thesis or publication, document the following.

## Earth Engine exports

- Confirm the six export tasks completed successfully; retain task IDs and timestamps in a local audit log.
- Confirm the expected 21 LGAs are present in every monthly table.
- Check start/end dates, month continuity, duplicate LGA-month keys and `source_image_count`.
- Check missing source observations and masked-pixel behaviour; distinguish missing months from valid zero values.
- Confirm the asset schema, LGA names/codes and boundary version used for the run.

## Climate and drought indices

- Verify units and temporal aggregation for every ERA5-Land and GLDAS variable.
- Independently verify the PET calculation, unit conversions and water-balance definition.
- Verify SPI/SPEI fitting choices, reference period, sample-size sufficiency, zero/negative values, distribution-fit diagnostics and standardisation.
- Confirm the treatment of missing months before rolling accumulation; do not allow a rolling window to bridge missing observations silently.
- Confirm vegetation and temperature condition baselines and the handling of MODIS QA masks.
- Report the shorter MODIS/GLDAS observation period separately from the climate record.

## Statistical inference

- Check serial autocorrelation and seasonality before interpreting Mann–Kendall significance.
- Verify Sen's slope units and time basis.
- Check correlation assumptions, effective sample size and multiple testing where relevant.
- Retain sensitivity analyses and diagnostic outputs, including SPEI fit and missingness audits.

## Spatial outputs

- Confirm the mapping boundary has the expected CRS and geometry validity.
- Confirm one-to-one LGA name/code matching and no unmatched polygons.
- Verify the map projection, scale, legend units, classification breaks and map date/period.

## Reproducibility record

For a public release, add a run date, Python/package versions, Earth Engine collection identifiers, boundary version, export task record, data dictionary and non-sensitive sample data. Do not include private asset credentials or unpublished outputs without authorisation.
