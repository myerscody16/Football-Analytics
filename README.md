# Football-Analytics

An end-to-end data platform for Premier League and Manchester United analytics, built
as a portfolio project to mirror a production setup: dev/test/prod environments,
infrastructure as code, CI/CD with tests that gate deployments, and a human approval
step before prod.

> Status: scaffolding. Most files describe what they will do; see the project stages
> below for what is built.

## Architecture

```
Bzzoiro API ──► Container Apps jobs ──► ADLS Gen2 ──► Bronze (external Delta)
   (batch + matchday stream,            raw JSON         │
    Bluesky fan posts)                                   ▼
                                    dbt Core on Databricks serverless SQL
                                       Silver ──► Gold (vendor-neutral)
                                                   │
                       ┌───────────────────────────┼──────────────────────────┐
                       ▼                           ▼                          ▼
             Metric views + Genie        Static dashboard (SWA)       ML: xG + match outcome
                       │
                       ▼
               Foundry agent
```

| Area | Folder | Tech |
| --- | --- | --- |
| Ingestion | `ingestion/` | Python, Azure Container Apps jobs, Key Vault |
| Orchestration | `databricks/` | Databricks bundle (jobs, schedules) |
| Transformation | `transform/` | dbt Core, `dbt-databricks`, Unity Catalog |
| Semantic layer | `semantic/` | Databricks metric views, Genie |
| Agent | `agent/` | Microsoft Foundry |
| Dashboard | `dashboard/` | Azure Static Web Apps (free tier, role-restricted) |
| ML | `ml/` | Hand-built xG and match outcome models |
| Infrastructure | `infra/terraform/` | Terraform (azurerm, azapi, databricks) |
| CI/CD | `.github/workflows/` | GitHub Actions with OIDC and environment approvals |

## Project stages

1. **Batch foundation**: infrastructure, batch ingestion, bronze/silver/gold, CI/CD.
2. **Matchday streaming**: live Man United match data, replay-tested in dev.
3. **Semantic layer and agent**: metric views, Genie space, Foundry agent, dashboard.
4. **Prediction and operations**: xG and match outcome models, monitoring.

## Getting started

```bash
uv sync                      # Python 3.12 dev environment
uv run pre-commit install    # gitleaks + lint on every commit
az login                     # needed for scripts/fetch.py (reads the API key from Key Vault)
```

Working with Claude Code? Start with [`CLAUDE.md`](CLAUDE.md) and
[`docs/claude-code.md`](docs/claude-code.md).

## Cost

The platform is designed to run for under $50/month at pay-as-you-go rates: serverless
compute only, jobs that scale to zero, and streaming only during Man United matches.

## Data

Match data comes from the Bzzoiro API. Raw vendor data is never committed to this
repository.
