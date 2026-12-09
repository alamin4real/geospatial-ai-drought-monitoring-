import tempfile
import unittest
from pathlib import Path
import pandas as pd

from scripts.validate_exports import validate_table


class ValidateTableTests(unittest.TestCase):
    def write_csv(self, folder, rows):
        path = Path(folder) / "sample.csv"
        pd.DataFrame(rows).to_csv(path, index=False)
        return path

    def test_valid_21_lga_panel(self):
        rows = []
        for lga in range(1, 22):
            for date in ["2000-01-01", "2000-02-01"]:
                rows.append({
                    "LGA_ID": lga, "ADM2_NAME": f"LGA {lga}",
                    "ADM2_CODE": f"NG{lga:02d}", "date": date,
                    "source_image_count": 2
                })
        with tempfile.TemporaryDirectory() as folder:
            result = validate_table(self.write_csv(folder, rows))
        self.assertEqual(result["lga_count"], 21)
        self.assertEqual(result["rows"], 42)
        self.assertEqual(result["lga_month_gaps"], {})

    def test_duplicate_lga_month_is_rejected(self):
        rows = []
        for lga in range(1, 22):
            rows.append({"LGA_ID": lga, "ADM2_NAME": f"LGA {lga}",
                         "ADM2_CODE": f"NG{lga:02d}", "date": "2000-01-01"})
        rows.append(rows[0].copy())
        with tempfile.TemporaryDirectory() as folder:
            path = self.write_csv(folder, rows)
            with self.assertRaisesRegex(ValueError, "duplicate"):
                validate_table(path)

    def test_missing_lga_is_rejected(self):
        rows = [{"LGA_ID": lga, "ADM2_NAME": f"LGA {lga}",
                 "ADM2_CODE": f"NG{lga:02d}", "date": "2000-01-01"}
                for lga in range(1, 21)]
        with tempfile.TemporaryDirectory() as folder:
            path = self.write_csv(folder, rows)
            with self.assertRaisesRegex(ValueError, "expected 21"):
                validate_table(path)


if __name__ == "__main__":
    unittest.main()
