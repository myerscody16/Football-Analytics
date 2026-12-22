# TODO(stage 1): unit tests for scripts/fetch.py
# - output path layout and timestamp format
# - nothing secret is printed (capture stdout/stderr, assert the fake key never appears)
# - betting/odds endpoints are refused
# Use a fake Key Vault client and httpx MockTransport; no network.
