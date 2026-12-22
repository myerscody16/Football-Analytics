# Dashboard

<!--
TODO(stage 3): static site on Azure Static Web Apps (free tier) for personal use.
Not public: every route requires the custom `dashboard_viewer` role
(see staticwebapp.config.json); invite only yourself.
Pages:
1. League table and recent form
2. United's results with xG for/against over the season
3. Post-match: shot map and key events
Data: scripts/export_gold.py writes small JSON extracts from gold at build time, so the
site has no live connection to Databricks. The portfolio page shows a screenshot.
-->
