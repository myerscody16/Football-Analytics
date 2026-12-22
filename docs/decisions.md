# Decisions

A short in-repo record of design decisions. The full discussion lives in the
"Portfolio data platform: decisions log" doc; this file keeps the outcome next to the
code. Add an entry whenever a PR makes or changes a decision.

| # | Decision | Why |
| --- | --- | --- |
| 1 | Azure is the single cloud; region East US 2 | Keep services in one provider; serverless availability |
| 2 | Naming: prefix `pitch`, resource type first, no region (`rg-pitch-dev`) | Consistent, short, project won't move regions |
| 3 | Three serverless Azure Databricks workspaces (dev/test/prod); Free Edition is a sandbox only | Separate-account metastore issues ruled out Free Edition as dev |
| 4 | Bzzoiro for batch and stream data; Goal API documented as fallback | Coverage and push streams; fallback if Bzzoiro fails in use |
| 5 | Ingestion and streaming on Azure Container Apps jobs | Cost nothing when idle; Zerobus not available on Free Edition |
| 6 | Container writes raw files and appends to bronze in one pass | One hop, simpler replay |
| 7 | Bronze external, silver and gold managed tables | Bronze survives workspace rebuilds; UC manages the rest |
| 8 | Vendor-shaped bronze, vendor-neutral gold | A neutral bronze schema was too much work; switching vendor reworks silver only |
| 9 | Stream only for Man United games, starting 5 min before kickoff | Cost; post-match batch is the source of truth |
| 10 | Two matchday refreshes above bronze (half time, full time) | Keeps compute cost down |
| 11 | dbt Core with `dbt-databricks`; no Airflow or Dagster for now | Databricks jobs orchestrate dbt |
| 12 | Databricks metric views for the semantic layer | Native, feeds Genie |
| 13 | Agent in Microsoft Foundry, querying gold through a Genie space only | Single governed access path |
| 14 | Dashboard on Azure Static Web Apps free tier, restricted to a custom role | No Power BI licensing cost; not public |
| 15 | Terraform for Azure and Unity Catalog; Databricks bundle for jobs and code | Clear split between infrastructure and deployable code |
| 16 | Human approval before any prod deployment | Production-like SDLC |
| 17 | API key in Azure Key Vault; Claude Code calls the API only via `scripts/fetch.py` | Public repo; key never in context or files |
| 18 | ML: xG and match outcome models, built by hand (no AutoML) | Portfolio value |
| 19 | No sports betting content | Scope decision |
| 20 | Terraform split into `bootstrap` (local state, once), `platform` (Azure) and `workspace` (Unity Catalog) stacks, one state per env | Databricks provider needs the workspace URL before planning |
| 21 | Serverless workspaces created with `azapi` (`computeMode = Serverless`) | `azurerm_databricks_workspace` can't set compute mode |
| 22 | Catalog managed storage in each env's own ADLS account, not workspace default storage; all UC securables `ISOLATED` | Shared regional metastore; data survives workspace rebuilds |
| 23 | CI identity via GitHub OIDC, scoped to test/prod resource groups; dev applied locally | No stored secrets; least privilege |
