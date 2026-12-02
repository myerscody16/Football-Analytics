---
name: explore-api
description: Pull sample data from the Bzzoiro (or Goal API) football API and profile it, without ever handling the API key. Use when exploring endpoints, checking field coverage (xG, shot coordinates, events) or preparing fixtures for tests.
---

# Explore the football API safely

The API key is in Azure Key Vault and must never be visible to you. All requests go
through `scripts/fetch.py`, which looks the key up itself, calls the API and writes the
response body to `data/raw/<vendor>/<endpoint>/<timestamp>.json`. It prints only the
output path, the HTTP status and the record count.

## Steps

1. Check what is already saved before fetching again: list `data/raw/`. The API has
   rate limits and every call counts.
2. Fetch: `uv run python scripts/fetch.py <endpoint> --param key=value`.
   - Never call the API with `curl`, `httpx` or ad-hoc Python. Never add logging of
     headers, URLs with query-string keys, or environment variables to `fetch.py`.
   - If `fetch.py` fails with an auth error, stop and tell the user. Do not try to
     find or set the key yourself.
3. Profile: `uv run python scripts/profile_raw.py data/raw/<vendor>/<endpoint>/`
   loads the files into DuckDB and reports fields, types, null rates and sample values.
   For ad-hoc questions, query the JSON with DuckDB (`read_json_auto`).
4. Write findings to `docs/data-profile/<vendor>-<endpoint>.md`: grain, keys, how IDs
   join across endpoints, coverage of the fields the dashboard needs (league table,
   results, xG for/against, shot map coordinates, match events), and gaps.
5. For test fixtures, copy a **trimmed** record or two into the relevant
   `tests/fixtures/` folder and replace real names/IDs with synthetic ones if the
   vendor's terms are unclear. Never commit anything from `data/`.

## Do not

- Do not commit `data/` or full payloads.
- Do not fetch odds or betting endpoints, even if the API offers them.
