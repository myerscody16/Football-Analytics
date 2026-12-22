# Platform stack: the Azure side of one environment.
#
#   rg-pitch-<env>       (created by bootstrap, read here)
#   ├── dbw-pitch-<env>  serverless Azure Databricks workspace (Premium)
#   ├── stpitch<env>     ADLS Gen2: raw/ (JSON landing), bronze/ (external Delta), catalog/ (managed tables)
#   ├── dbac-pitch-<env> access connector: the identity Unity Catalog uses to reach storage
#   └── budget-pitch-<env>  monthly cost alert
#
# Unity Catalog objects that sit on top of this (credentials, external locations,
# catalog, schemas, grants, SQL warehouse) live in the workspace stack, because the
# Databricks provider needs the workspace URL to exist before it can plan.

locals {
  env = var.environment

  names = {
    workspace        = "dbw-pitch-${local.env}"
    storage_account  = coalesce(var.storage_account_name, "stpitch${local.env}")
    access_connector = "dbac-pitch-${local.env}"
    budget           = "budget-pitch-${local.env}"
  }

  # raw: immutable JSON written by the ingestion jobs (also the replay source for dev)
  # bronze: external Delta tables, vendor-shaped
  # catalog: storage root for the environment catalog's managed (silver/gold) tables
  containers = toset(["raw", "bronze", "catalog"])

  tags = {
    project     = "pitch"
    environment = local.env
    managed_by  = "terraform"
    stack       = "platform"
  }
}

data "azurerm_resource_group" "env" {
  name = "rg-pitch-${local.env}"
}

# ---------------------------------------------------------------------------
# Databricks workspace (serverless)
# ---------------------------------------------------------------------------
# azurerm_databricks_workspace can't create serverless workspaces: computeMode must be
# sent in the initial PUT, so this uses azapi against the ARM API directly. This is the
# same approach Microsoft's Azure Verified Module for Databricks uses.
# Serverless mode rejects managedResourceGroupId, VNet injection, access connectors on
# the workspace and default catalog settings, so none are set.

resource "azapi_resource" "workspace" {
  type      = "Microsoft.Databricks/workspaces@2026-01-01"
  name      = local.names.workspace
  parent_id = data.azurerm_resource_group.env.id
  location  = data.azurerm_resource_group.env.location
  tags      = local.tags

  body = {
    sku = {
      name = "premium" # Unity Catalog, serverless and Genie need Premium
    }
    properties = {
      computeMode = "Serverless"
    }
  }

  response_export_values = [
    "properties.workspaceUrl",
    "properties.workspaceId",
  ]

  # Compute mode can't change after creation; a change here means a new workspace.
  lifecycle {
    prevent_destroy = true
  }
}

# ---------------------------------------------------------------------------
# Data lake storage
# ---------------------------------------------------------------------------

resource "azurerm_storage_account" "lake" {
  name                            = local.names.storage_account
  resource_group_name             = data.azurerm_resource_group.env.name
  location                        = data.azurerm_resource_group.env.location
  account_kind                    = "StorageV2"
  account_tier                    = "Standard"
  account_replication_type        = "LRS" # cheapest; data can be re-ingested from the API
  access_tier                     = "Hot"
  is_hns_enabled                  = true # ADLS Gen2, required for abfss:// and Unity Catalog
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  shared_access_key_enabled       = false # identities only: access connector, Container Apps MI
  tags                            = local.tags

  blob_properties {
    delete_retention_policy {
      days = var.soft_delete_retention_days
    }

    container_delete_retention_policy {
      days = var.soft_delete_retention_days
    }
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_storage_container" "lake" {
  for_each = local.containers

  name                  = each.key
  storage_account_id    = azurerm_storage_account.lake.id
  container_access_type = "private"
}

# Raw JSON is only needed for replays and reprocessing. Move it to Cool after a month
# and delete it after the retention window to keep storage cost flat.
resource "azurerm_storage_management_policy" "lake" {
  storage_account_id = azurerm_storage_account.lake.id

  rule {
    name    = "raw-tiering"
    enabled = true

    filters {
      blob_types   = ["blockBlob"]
      prefix_match = ["raw/"]
    }

    actions {
      base_blob {
        tier_to_cool_after_days_since_modification_greater_than = 30
        delete_after_days_since_modification_greater_than       = var.raw_retention_days
      }
    }
  }
}

# ---------------------------------------------------------------------------
# Unity Catalog access to storage
# ---------------------------------------------------------------------------

resource "azurerm_databricks_access_connector" "unity" {
  name                = local.names.access_connector
  resource_group_name = data.azurerm_resource_group.env.name
  location            = data.azurerm_resource_group.env.location
  tags                = local.tags

  identity {
    type = "SystemAssigned"
  }
}

# Scoped to this environment's lake only.
resource "azurerm_role_assignment" "unity_storage" {
  scope                = azurerm_storage_account.lake.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_databricks_access_connector.unity.identity[0].principal_id
}

# ---------------------------------------------------------------------------
# Cost guardrail
# ---------------------------------------------------------------------------
# Serverless DBUs for an Azure Databricks workspace are billed through Azure against
# the workspace resource, so a resource-group budget sees them along with storage.
# Budgets only alert; they never stop spend.

resource "azurerm_consumption_budget_resource_group" "env" {
  # nonsensitive() only unwraps the yes/no answer; the address itself stays redacted.
  count = nonsensitive(var.budget_contact_email != null) ? 1 : 0

  name              = local.names.budget
  resource_group_id = data.azurerm_resource_group.env.id
  amount            = var.monthly_budget_usd
  time_grain        = "Monthly"

  time_period {
    start_date = var.budget_start_date
  }

  notification {
    enabled        = true
    operator       = "GreaterThan"
    threshold      = 80
    threshold_type = "Forecasted"
    contact_emails = [var.budget_contact_email]
  }

  notification {
    enabled        = true
    operator       = "GreaterThanOrEqualTo"
    threshold      = 100
    threshold_type = "Actual"
    contact_emails = [var.budget_contact_email]
  }

  lifecycle {
    # Azure rejects edits to the start date of an existing budget.
    ignore_changes = [time_period]
  }
}
