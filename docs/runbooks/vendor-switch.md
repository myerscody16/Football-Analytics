# Runbook: switching from Bzzoiro to Goal API

<!--
TODO(stage 1, document only): Goal API is the backup vendor if Bzzoiro fails in use.

- Trigger criteria: sustained outages, missing fields the dashboard needs, licensing.
- Steps: add a Goal API client in ingestion/src/pitch_ingest/clients/goal_api.py, new
  bronze tables (vendor-shaped), new stg_goal_api__* silver models, remap IDs into the
  existing vendor-neutral gold layer. Gold, metric views, agent and dashboard should
  not change.
- One-time rework is accepted (see docs/decisions.md #8).
-->
