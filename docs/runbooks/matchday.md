# Runbook: matchday streaming

<!--
TODO(stage 2): Write once the stream job exists.

- How the stream is triggered (schedule computed from fixtures, start = kickoff - 5 min).
- What to check before kickoff (job revision, Key Vault access, bronze table health).
- Half-time and full-time dbt refresh: how they are triggered and how to rerun one.
- What to do if the push stream drops (reconnect policy, gap backfill from batch).
- Post-match: batch reload overwrites stream-derived rows; how to verify reconciliation.
- How to record a stream to replay files for dev testing.
-->
