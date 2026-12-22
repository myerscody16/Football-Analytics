"""Work out when to start and stop streaming.

TODO(stage 2): from the fixtures in bronze/silver, find Man United matches and compute
start = kickoff - 5 minutes, stop = kickoff + ~2h15m (or vendor full-time signal).
All times handled in UTC; convert only for display. Used to create/trigger the
Container Apps job execution for each match.
"""
