"""Append records to bronze external Delta tables.

TODO(stage 1): use the `deltalake` library to append to tables registered in Unity
Catalog as external tables (pitch_<env>.bronze.*). Add ingestion metadata columns:
_ingested_at, _run_id, _source_file, _vendor. Idempotency: skip records already
written for the same run window (merge on vendor id + _run_id, or pre-check).
Schema: vendor-shaped; allow additive schema evolution, fail on type changes.
"""
