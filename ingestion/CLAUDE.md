# ingestion/

Python 3.12 package `pitch_ingest`, built into one container image that runs as Azure
Container Apps **jobs** (scheduled for batch, event/manual-triggered for matchday).

- Vendor-specific code lives only in `clients/`. Everything else talks to the
  `MatchDataClient` protocol in `clients/base.py`, so Goal API can replace Bzzoiro.
- Secrets come from Key Vault via managed identity at runtime. Never read keys from
  files, never log headers or env vars.
- Each run writes raw JSON to ADLS and appends the same records to the bronze Delta
  table in one pass. Writes must be idempotent: re-running a window must not duplicate
  bronze rows (dedupe on vendor record id + ingestion window).
- Unit tests run offline with fixtures in `tests/fixtures/`. No test may call the
  real API, Key Vault or storage.
