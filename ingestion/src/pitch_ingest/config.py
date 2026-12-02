"""Runtime configuration for ingestion jobs.

TODO(stage 1): implement a settings object (pydantic-settings) with non-secret values:
environment (dev/test/prod), Key Vault name, storage account and container names,
bronze table paths, competition and season scope, Man United team id, rate limits.
Secrets are never settings; they are fetched from Key Vault by secrets.py.
"""
