"""Structured logging and run metrics.

TODO(stage 1): JSON logs to stdout (Container Apps sends them to Log Analytics with
minimal retention). Log run id, job type, endpoint, record counts, durations and
errors. Redact anything that looks like a key or auth header.
TODO(stage 4): emit freshness and volume metrics used by monitoring.
"""
