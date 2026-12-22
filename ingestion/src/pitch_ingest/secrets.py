"""Key Vault access for ingestion jobs.

TODO(stage 1): fetch the vendor API key with DefaultAzureCredential (managed identity in
Container Apps, `az login` locally). Cache it in memory for the job's lifetime. Never
log it, never write it to disk, never put it in an exception message.
"""
