"""Entrypoint for the scheduled batch job (`pitch-batch`).

TODO(stage 1):
- Parse which datasets to load (fixtures, results, standings, match detail) and the
  time window (default: since last successful watermark).
- Pull through the vendor client, write raw JSON and append to bronze via writers/.
- Record a watermark per dataset so re-runs are incremental and idempotent.
- Post-match: reload full match detail; this batch load is the source of truth and
  supersedes stream-derived rows.
- Exit non-zero on failure so Container Apps marks the execution failed.
"""
