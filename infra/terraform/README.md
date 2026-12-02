# Terraform: Azure Databricks infrastructure

Infrastructure as code for the three Databricks environments. Jobs, schedules and job
code are **not** here; they ship with the Databricks bundle in `databricks/`.

## Why Terraform (and not the REST API or the bundle)

- **Terraform** covers both clouds involved, Azure (workspace, storage, identities,
  budgets) and Databricks (Unity Catalog, warehouses, grants), with plan/apply
  review, drift detection and state. That suits long-lived infrastructure.
- **Scripts against the Databricks REST API / SDK** would need their own idempotency,
  ordering and drift handling. That's fine for one-off tasks, but it's reinventing Terraform.
- **Databricks bundles** are built for deployable code (jobs, pipelines, dashboards). They
  don't create workspaces, storage or metastore-level objects like storage credentials.

## Layout

```
infra/terraform/
├── bootstrap/          run once, local state: state storage, env resource groups, CI identity (OIDC)
├── stacks/
│   ├── platform/       per env, Azure: serverless workspace (azapi), ADLS Gen2, access connector, budget
│   └── workspace/      per env, Databricks: storage credential, external locations, catalog,
│                       schemas, serverless SQL warehouse, grants
├── envs/
│   ├── backend.hcl     shared remote backend settings
│   └── <env>/          platform.tfvars, workspace.tfvars (non-sensitive only)
└── tf.sh               ./tf.sh <env> <stack> <command>
```

One stack, three state files: `dev/platform.tfstate`, `test/platform.tfstate`, and so on.
`platform` and `workspace` are separate because the Databricks provider needs the
workspace URL before it can plan. Creating a workspace and configuring it in the same
run is a known source of provider errors.

### What gets created per environment

| Resource | Name (dev) | Notes |
| --- | --- | --- |
| Resource group | `rg-pitch-dev` | Created by bootstrap |
| Databricks workspace | `dbw-pitch-dev` | Premium, **serverless** compute mode |
| Storage account (ADLS Gen2) | `stpitchdev` | Containers `raw`, `bronze`, `catalog`; key auth disabled; raw → Cool at 30 days, deleted at 365 |
| Access connector | `dbac-pitch-dev` | Storage Blob Data Contributor on this storage account only |
| Budget | `budget-pitch-dev` | Alerts at 80% forecast and 100% actual (dev $15, test $10, prod $25) |
| Storage credential | `sc_pitch_dev` | Isolated to this workspace |
| External locations | `el_pitch_dev_raw` (read-only), `_bronze`, `_catalog` | Isolated to this workspace |
| Catalog | `pitch_dev` | Isolated; managed storage in `catalog/`; schemas `bronze`, `silver`, `gold` |
| SQL warehouse | `sqlw-pitch-dev` | Serverless Pro, 2X-Small, 1 cluster, 5-minute auto-stop |

All three workspaces share East US 2's single Unity Catalog metastore. Isolation
modes and workspace bindings are what keep dev from seeing prod.

## First-time setup

Prerequisites: Terraform ≥ 1.9, Azure CLI, an Azure subscription where you are Owner,
and Databricks account admin rights.

```bash
az login
export ARM_SUBSCRIPTION_ID=<subscription id>   # never commit this

# 1. Bootstrap (once)
cd infra/terraform/bootstrap
terraform init && terraform apply
terraform output   # note ci_client_id and tenant_id for GitHub secrets
```

2. **Unity Catalog permissions for CI** (once, as a Databricks account admin, in any
   workspace SQL editor after the first workspace exists). Use the CI app's client ID:

   ```sql
   GRANT CREATE CATALOG, CREATE EXTERNAL LOCATION, CREATE STORAGE CREDENTIAL
   ON METASTORE TO `<ci_client_id>`;
   ```

   Do the same for your own user if you aren't a metastore admin.

3. **Dev, from your machine**

   ```bash
   cp stacks/platform/personal.auto.tfvars.example  stacks/platform/personal.auto.tfvars
   cp stacks/workspace/personal.auto.tfvars.example stacks/workspace/personal.auto.tfvars
   # edit both copies (gitignored)

   export DATABRICKS_AUTH_TYPE=azure-cli
   ./tf.sh dev platform plan   && ./tf.sh dev platform apply
   ./tf.sh dev workspace plan  && ./tf.sh dev workspace apply
   ```

4. **GitHub, for test and prod**
   - Secrets: `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`,
     `TF_DEVELOPER_USER_NAME`, `TF_BUDGET_CONTACT_EMAIL`. These are secrets rather than
     variables so they're masked in public Actions logs.
   - Environments `test` and `prod`. Add yourself as a required reviewer on `prod`.
   - Variable `TF_CI_ENABLED=true` to turn on plan and apply jobs.

`tf.sh` refuses to `apply`/`destroy`/`import` test or prod outside CI.

## Cost notes

Idle cost is close to zero: serverless workspaces and warehouses bill only while
running, and storage for this data volume costs cents. The budgets are the backstop.
Before changing warehouse size, auto-stop or adding resources, use the `cost-check`
Claude Code skill.

## Not here yet

Container Apps (environment, jobs, registry), Static Web Apps and Log Analytics are
added as their own stacks when those components are built. The Key Vault holding the
API key was created by hand; reference or import it in the ingestion stack.
