# Version 2 repository validation layer

This addition preserves the original research notebook and introduces a repeatable structural check for its six Earth Engine CSV exports.

## Run

In Colab or a local Python environment, install the packages in `requirements.txt`, then run:

```bash
python scripts/validate_exports.py /path/to/Adamawa_Objective1
```

The folder must contain CSVs whose names begin with the six export prefixes defined in the script. The script checks required columns (`LGA_ID`, `ADM2_NAME`, `ADM2_CODE`, `date`), date parsing, integer LGA IDs, 21 distinct LGAs, duplicate LGA-month keys and missing months within each LGA's observed date range.

## Tests

```bash
python -m unittest discover -s tests -v
```

The included tests use synthetic data. They test the validator only; they are not evidence that the user's Earth Engine exports or drought results have passed validation.

## Interpretation

- A PASS is a structural data check, not scientific validation.
- Missing-month warnings must be reviewed against each product's actual observation period and export behaviour.
- The current export helper attaches `source_image_count` to monthly images, but the ERA5-Land monthly collection is built separately. Its table may therefore lack that field. This is reported as a warning rather than silently assumed.
- This validation does not test coordinate reference systems, raster QA masks, physical units, PET equations, probability-distribution fit, temporal autocorrelation, trend-test assumptions or spatial positional accuracy.
