"""Entrypoint for the matchday stream job (`pitch-stream`).

TODO(stage 2):
- Started 5 minutes before kickoff of a Man United match (see match_window.py).
- Connect to the vendor push stream, write each message to raw and append to the
  bronze live-events table in small micro-batches.
- Run the Bluesky fan-post stream alongside (bluesky.py).
- Stop after full time + buffer, or when the vendor signals match end.
- Reconnect with backoff; record gaps so the post-match batch can reconcile them.
"""
