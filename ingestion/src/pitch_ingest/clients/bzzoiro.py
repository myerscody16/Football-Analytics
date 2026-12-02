"""Bzzoiro API client (primary vendor).

TODO(stage 1): implement MatchDataClient for Bzzoiro's REST endpoints; retries with
backoff on 429/5xx; respect documented rate limits; pagination.
TODO(stage 2): websocket push stream for live match events.
Confirm Premier League coverage and licensing terms before widening batch scope.
"""
