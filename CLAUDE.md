# Football-Analytics

A personal, public portfolio data platform. It ingests football (soccer) data from the
Bzzoiro API, builds a medallion lakehouse on Azure Databricks, and serves Manchester
United and Premier League analytics through a static dashboard, a semantic layer and an
AI agent. It is built to look like a production setup: three environments, tests that
gate deployments, CI/CD and infrastructure as code.

## Ground rules (read these first)

1. **Secrets never enter your context.** The Bzzoiro API key lives in Azure Key Vault.
   Do not read `.env` files, Terraform state, `~/.azure`, `~/.databrickscfg`, or print
   environment variables, tokens or request headers. Every API call goes through
   `scripts/fetch.py`, which reads the key itself and writes only response bodies to
   `data/raw/`. A hook in `.claude/hooks/guard_secrets.py` enforces most of this; do
   not try to work around it.
2. **This repo is public.** Never commit API responses, keys, tenant/subscription IDs,
   or personal emails. `data/` is gitignored and must stay that way (Bzzoiro's terms
   may not allow republishing its data).
3. **Cost ceiling: under $50/month across everything.** Pay-as-you-go rates, no trial
   credits. Prefer serverless and scale-to-zero. Any new cloud resource needs a cost
   note in its PR (use the `cost-check` skill).
4. **Prod is CI-only.** Never deploy, apply or run anything against `test` or `prod`
   from a local session. Those go through GitHub Actions, and prod has a manual
   approval step. Locally you may work against `dev` only.
5. **No sports betting** features, odds data or betting language anywhere in the project.
6. **Work on a branch and open a PR.** Never push to `main` and never force-push.

## Architecture at a glance

| Layer | Technology | Notes |
| --- | --- | --- |
| Ingestion (batch) | Python job on Azure Container Apps | Scheduled pulls from Bzzoiro (Goal API is the documented fallback) |
| Ingestion (stream) | Python job on Azure Container Apps | Man United games only, starts 5 min before kickoff; push stream plus Bluesky fan posts |
| Landing | ADLS Gen2 | Container writes raw JSON and appends to bronze in one pass |
| Bronze | Unity Catalog **external** Delta tables | Vendor-shaped schema (not vendor-neutral) |
| Silver / Gold | dbt Core (`dbt-databricks`) **managed** tables | Gold is vendor-neutral; matchday refreshes at half time and full time |
| Semantic layer | Databricks metric views + a Genie space | |
| Agent | Microsoft Foundry agent querying the Genie space | Basic questions on recent trends and the latest match |
| Dashboard | Static site on Azure Static Web Apps (free tier) | Restricted to a custom role; not public |
| ML (later) | xG model and match outcome model, built by hand | No AutoML |
| IaC | Terraform for Azure + Unity Catalog objects; Databricks bundle for jobs | |

Post-match batch load is the source of truth; the stream is for live views only.

## Environments and naming

- Three serverless Azure Databricks workspaces: `dev`, `test`, `prod`. Databricks Free
  Edition is only a scratch sandbox.
- Region: **East US 2** for everything.
- Naming: prefix `pitch`, resource type first, no region:
  `rg-pitch-dev`, `dbw-pitch-prod`, `stpitchtest` (storage accounts have no hyphens).
- Unity Catalog catalogs: `pitch_dev`, `pitch_test`, `pitch_prod`, each with schemas
  `bronze`, `silver`, `gold`.

## Repo map

```
.claude/            Claude Code settings, hooks, subagents and skills
.github/workflows/  CI (lint/test on PR) and deploy pipelines
docs/               Architecture notes, decisions, runbooks
scripts/            Developer utilities, including fetch.py (the only way to call the API)
ingestion/          Container Apps jobs: batch and matchday stream ingestion
databricks/         Databricks bundle: jobs, schedules, bronze table registration
transform/          dbt project: silver and gold models, tests, docs
semantic/           Metric views and Genie space definitions
agent/              Foundry agent config, prompts and evals
ml/                 xG and match outcome models (project 4)
dashboard/          Static dashboard for Azure Static Web Apps
infra/terraform/    Terraform for Azure resources and Unity Catalog objects
data/               Local, gitignored API samples and scratch output
```

Some folders have their own `CLAUDE.md` with conventions for that area. Read it before
working there.

## Project order

Each project builds on the previous one. Finish and merge one before starting the next.

1. **Batch foundation**: IaC, ingestion batch job, bronze, dbt silver/gold, CI/CD, tests.
2. **Matchday streaming**: stream job, replay-based dev testing, half-time/full-time refresh.
3. **Semantic layer and agent**: metric views, Genie space, Foundry agent, dashboard.
4. **Prediction and operations**: xG and match outcome models, monitoring.

Design decisions are recorded in the "Portfolio data platform: decisions log" doc (kept
outside the repo, with a Build checklist tab). When a PR makes or changes a design
decision, summarise it in `docs/decisions.md` and say so in the PR description.

## Commands

Python is managed with `uv`. Run everything from the repo root unless noted.

```bash
uv sync                                   # install dev dependencies
uv run ruff check . && uv run ruff format --check .
uv run pytest                             # unit tests (no cloud access needed)
uv run python scripts/fetch.py <endpoint> [--param key=value]   # call the API safely

cd transform && uv run dbt parse          # validate the dbt project
cd transform && uv run dbt build --target dev   # asks first; costs warehouse time

databricks bundle validate -t dev         # from databricks/
terraform fmt -recursive infra/terraform
./infra/terraform/tf.sh dev <platform|workspace> plan   # asks first; dev only
pre-commit run --all-files                # gitleaks, ruff, formatting
```

## Coding conventions

- Python 3.12, type hints everywhere, `ruff` for lint and format, `pytest` for tests.
  Keep cloud calls behind small interfaces so unit tests run offline against fixtures
  in `tests/fixtures/` (synthetic or trimmed samples, never full vendor payloads).
- SQL/dbt: lowercase keywords, one model per file, `stg_`/`int_` in silver and
  `fct_`/`dim_` in gold. Every model gets a YAML entry with a description and at least
  a uniqueness and not-null test on its key.
- Terraform: one resource type per concept, `snake_case` names, variables documented,
  no hard-coded IDs or emails (use variables and gitignored `*.auto.tfvars`).
- Comments explain *why*, not *what*. Placeholder files describe what they will do and
  link to the project stage that fills them in.
- Commits: conventional style (`feat:`, `fix:`, `chore:`, `docs:`, `test:`, `ci:`).

## When you finish a task

- Run lint and tests and fix what fails before saying you're done.
- Update the README or the folder's `CLAUDE.md` if you changed how something works.
- In the PR description: what changed, why, how it was tested, cost impact, and any
  decision a human still needs to make.
