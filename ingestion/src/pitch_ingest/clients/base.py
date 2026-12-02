"""Vendor-agnostic client interface.

TODO(stage 1): define a `MatchDataClient` Protocol the jobs depend on, e.g.
- competitions(), teams(competition, season), fixtures(competition, season)
- match_results(window), standings(competition, season)
- match_detail(match_id): lineups, events, shots with x/y and xG
- live_stream(match_id) -> async iterator of push messages (stage 2)
Return raw vendor payloads plus minimal metadata; mapping to a neutral schema happens
in dbt (gold), not here.
"""
