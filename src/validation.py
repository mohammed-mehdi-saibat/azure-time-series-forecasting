import csv
import math
from pathlib import Path
from datetime import datetime

PROJECT_ROOT = Path(__file__).resolve().parents[1]

CSV_PATH = (
    PROJECT_ROOT
    / "data"
    / "raw"
    / "pjme-hourly-6951852bda3c4588058217-6b0301ed73529299939021.csv"
)

EXPECTED_COLUMNS = ["Datetime", "PJME_MW"]


def validate_csv(path):
    if not path.is_file():
        raise FileNotFoundError(path)

    total_rows = 0
    malformed_rows = 0
    missing_values = 0
    invalid_dates = 0
    invalid_values = 0
    duplicate_timestamps = 0

    timestamps = set()

    with path.open(
        "r",
        encoding="utf-8-sig",
        newline=""
    ) as file:

        reader = csv.reader(file, strict=True)
        columns = next(reader, [])

        if columns != EXPECTED_COLUMNS:
            raise ValueError(
                f"Unexpected columns: {columns}"
            )

        for row in reader:
            total_rows += 1

            if len(row) != len(EXPECTED_COLUMNS):
                malformed_rows += 1
                continue

            date, consumption = row

            missing_values += sum(
                not value.strip() for value in row
            )

            if date.strip():
                try:
                    timestamp = datetime.strptime(
                        date,
                        "%Y-%m-%d %H:%M:%S"
                    )

                    if timestamp in timestamps:
                        duplicate_timestamps += 1

                    timestamps.add(timestamp)

                except ValueError:
                    invalid_dates += 1

            if consumption.strip():
                try:
                    if not math.isfinite(float(consumption)):
                        invalid_values += 1
                except ValueError:
                    invalid_values += 1

    print("=" * 50)
    print("CSV VALIDATION REPORT")
    print("=" * 50)

    print(f"File: {path.name}")
    print(f"File size: {path.stat().st_size} bytes")
    print(f"Columns: {columns}")
    print(f"Total rows: {total_rows}")
    print(f"Malformed rows: {malformed_rows}")
    print(f"Missing values: {missing_values}")
    print(f"Invalid dates: {invalid_dates}")
    print(f"Invalid numeric values: {invalid_values}")
    print(f"Duplicate timestamps: {duplicate_timestamps}")

    if timestamps:
        print(f"First timestamp: {min(timestamps)}")
        print(f"Last timestamp: {max(timestamps)}")

    if (
        total_rows == 0
        or malformed_rows > 0
        or invalid_dates > 0
        or invalid_values > 0
    ):
        raise ValueError("CSV structural validation failed.")

    print("=" * 50)
    print("CSV STRUCTURAL VALIDATION PASSED")
    print("=" * 50)


if __name__ == "__main__":
    validate_csv(CSV_PATH)