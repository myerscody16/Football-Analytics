"""Profile saved API responses with DuckDB.

TODO(stage 1): implement.
- CLI: `profile_raw.py <folder of JSON files>`.
- Load with duckdb read_json_auto, flatten nested structs one level at a time.
- Report per field: type, null rate, distinct count, min/max for numbers and dates,
  three sample values.
- Flag the fields the dashboard depends on: standings, results, xG, shot x/y, event
  types and minutes.
"""
