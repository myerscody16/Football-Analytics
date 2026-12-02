"""Write raw vendor payloads to ADLS Gen2.

TODO(stage 1): path layout raw/<vendor>/<dataset>/ingest_date=YYYY-MM-DD/<run_id>.json
(stream: newline-delimited JSON per micro-batch). Uses managed identity.
Raw files are immutable and double as replay input for dev testing.
"""
