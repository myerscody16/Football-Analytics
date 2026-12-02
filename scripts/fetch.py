"""Call the football API on a developer's behalf without exposing the API key.

This is the only sanctioned way to call the vendor API from a dev machine or a
Claude Code session (see CLAUDE.md, rule 1).

TODO(stage 1): implement.
- CLI: `fetch.py <endpoint> [--param key=value ...] [--vendor bzzoiro|goal_api]`.
- Read the key from Azure Key Vault with DefaultAzureCredential (your `az login`).
  Vault name comes from a non-secret config value, not hard-coded.
- Call the API with httpx; respect rate limits and retry 429/5xx with backoff.
- Write the response body only to data/raw/<vendor>/<endpoint>/<UTC timestamp>.json.
- Print only: output path, HTTP status, record count. Never print headers, the full
  URL if it carries the key, the key, or any environment variable.
- Refuse odds/betting endpoints (project rule 5).
"""
