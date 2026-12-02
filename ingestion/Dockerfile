# TODO(stage 1): container image for the batch and stream jobs.
# - Base: python:3.12-slim; install with uv from ingestion/pyproject.toml + uv.lock.
# - Run as a non-root user.
# - No secrets baked in; the job's managed identity reads Key Vault at runtime.
# - ENTRYPOINT chosen per job: `pitch-batch` or `pitch-stream`.
# - Image pushed to Azure Container Registry (Basic SKU) by CI, tagged with the git SHA.
