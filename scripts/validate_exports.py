#!/usr/bin/env python3
"""Validate the six monthly Earth Engine CSV exports used by the Adamawa workflow.

This script checks file presence, required administrative/date fields, duplicate
LGA-month keys, the expected 21-LGA panel, and monthly date continuity per LGA.
It does not validate scientific correctness, raster masks, units, or index fits.
"""
from __future__ import annotations

import argparse
from pathlib import Path
import sys
import pandas as pd

EXPORTS = {
    "chirps": "obj1_chirps_monthly_lga",
    "era5": "obj1_era5land_monthly_lga",
    "evi": "obj1_modis_evi_monthly_lga",
    "lst": "obj1_modis_lst_monthly_lga",
    "sm_top": "obj1_gldas_sm_top_monthly_lga",
    "sm_root": "obj1_gldas_sm_root_monthly_lga",
}
REQUIRED = {"LGA_ID", "ADM2_NAME", "ADM2_CODE", "date"}


def locate_csv(folder: Path, stem: str) -> Path:
    matches = sorted(folder.glob(stem + "*.csv"), key=lambda p: p.stat().st_mtime)
    if not matches:
        raise FileNotFoundError(f"No CSV found for export prefix '{stem}' in {folder}")
    return matches[-1]


def validate_table(path: Path, expected_lgas: int = 21) -> dict:
    df = pd.read_csv(path)
    missing = REQUIRED.difference(df.columns)
    if missing:
        raise ValueError(f"{path.name}: missing required columns {sorted(missing)}")

    df["date"] = pd.to_datetime(df["date"], errors="coerce")
    if df["date"].isna().any():
        raise ValueError(f"{path.name}: invalid or missing dates")
    if df["LGA_ID"].isna().any():
        raise ValueError(f"{path.name}: missing LGA_ID values")

    numeric_ids = pd.to_numeric(df["LGA_ID"], errors="coerce")
    if numeric_ids.isna().any() or (numeric_ids % 1 != 0).any():
        raise ValueError(f"{path.name}: LGA_ID must contain integer values")
    df["LGA_ID"] = numeric_ids.astype(int)

    n_lgas = df["LGA_ID"].nunique()
    if n_lgas != expected_lgas:
        raise ValueError(f"{path.name}: expected {expected_lgas} LGAs, found {n_lgas}")

    duplicated = df.duplicated(["LGA_ID", "date"], keep=False)
    if duplicated.any():
        examples = df.loc[duplicated, ["LGA_ID", "date"]].head(5).to_dict("records")
        raise ValueError(f"{path.name}: duplicate LGA-month keys, examples={examples}")

    # Check each LGA's own observed sequence. Missing months are reported rather
    # than silently filled; source collections may legitimately start at different dates.
    gaps = {}
    for lga_id, group in df.groupby("LGA_ID"):
        dates = pd.DatetimeIndex(group["date"].sort_values().unique())
        if len(dates) > 1:
            expected = pd.date_range(dates.min(), dates.max(), freq="MS")
            absent = expected.difference(dates)
            if len(absent):
                gaps[int(lga_id)] = [d.strftime("%Y-%m-%d") for d in absent[:12]]

    return {
        "file": path.name,
        "rows": int(len(df)),
        "lga_count": int(n_lgas),
        "start": df["date"].min().strftime("%Y-%m-%d"),
        "end": df["date"].max().strftime("%Y-%m-%d"),
        "duplicate_keys": 0,
        "lga_month_gaps": gaps,
        "source_image_count_present": "source_image_count" in df.columns,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folder", type=Path, help="Folder containing the six exported CSV files")
    parser.add_argument("--expected-lgas", type=int, default=21)
    args = parser.parse_args()

    failures = 0
    for name, stem in EXPORTS.items():
        try:
            path = locate_csv(args.folder, stem)
            result = validate_table(path, args.expected_lgas)
            print(f"PASS {name}: {result}")
            if result["lga_month_gaps"]:
                print(f"WARNING {name}: missing months by LGA: {result['lga_month_gaps']}")
            if not result["source_image_count_present"]:
                print(f"WARNING {name}: source_image_count field is absent")
        except Exception as exc:
            failures += 1
            print(f"FAIL {name}: {exc}", file=sys.stderr)

    print(f"\nCompleted: {len(EXPORTS) - failures}/{len(EXPORTS)} export tables passed structural checks.")
    return 1 if failures else 0


if __name__ == "__main__":
    raise SystemExit(main())
