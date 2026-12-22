# Architecture

<!--
TODO(stage 1): Replace this outline with the real write-up once the batch foundation is
built. Keep it readable for a hiring manager: one diagram, then a short section per layer.

Sections to write:
1. Context and goals: portfolio project, production-like SDLC, < $50/month.
2. Environments: three serverless Azure Databricks workspaces (dev/test/prod), one
   Unity Catalog metastore in East US 2, one isolated catalog per environment.
3. Ingestion: Container Apps jobs (batch on a schedule; stream from 5 min before
   kickoff for Man United games). Each run writes raw JSON and appends to bronze.
4. Lakehouse layers: bronze (external, vendor-shaped), silver (cleaned, still vendor
   IDs), gold (vendor-neutral facts and dimensions, managed tables).
5. Matchday refresh: two dbt runs per game (half time, full time); post-match batch
   load is the source of truth.
6. Serving: metric views, Genie space, Foundry agent, static dashboard.
7. CI/CD: PR checks, deploy to test on merge, manual approval to prod.
8. Security: Key Vault, managed identities, OIDC from GitHub, no secrets in repo.
9. Cost model: what runs when, and the monthly estimate.
-->
