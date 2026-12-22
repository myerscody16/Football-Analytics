# Workspace stack: Unity Catalog objects and compute for one environment.
#
#   storage credential  sc_pitch_<env>               (access connector identity)
#   external locations  el_pitch_<env>_raw (read-only), _bronze, _catalog
#   catalog             pitch_<env>  (managed storage root in the lake's catalog/ container)
#   schemas             bronze, silver, gold
#   SQL warehouse       sqlw-pitch-<env>  (serverless, smallest size, short auto-stop)
#
# Everything is ISOLATED and bound to this environment's workspace only. All three
# workspaces share the region's single Unity Catalog metastore, so isolation is what
# stops dev from reading prod data.

data "terraform_remote_state" "platform" {
  backend = "azurerm"

  config = {
    resource_group_name  = var.tfstate_resource_group_name
    storage_account_name = var.tfstate_storage_account_name
    container_name       = "tfstate"
    key                  = "${var.environment}/platform.tfstate"
    use_azuread_auth     = true
  }
}

locals {
  env      = var.environment
  platform = data.terraform_remote_state.platform.outputs

  lake_host = "${local.platform.storage_account_name}.dfs.core.windows.net"

  names = {
    storage_credential = "sc_pitch_${local.env}"
    catalog            = "pitch_${local.env}"
    warehouse          = "sqlw-pitch-${local.env}"
  }

  external_locations = {
    raw = {
      url       = "abfss://raw@${local.lake_host}/"
      read_only = true # written only by ingestion jobs through their own identity
      comment   = "Immutable raw JSON from the ingestion jobs; replay and reprocessing source."
    }
    bronze = {
      url       = "abfss://bronze@${local.lake_host}/"
      read_only = false
      comment   = "Bronze external Delta tables, vendor-shaped."
    }
    catalog = {
      url       = "abfss://catalog@${local.lake_host}/"
      read_only = false
      comment   = "Managed storage root for the ${local.names.catalog} catalog."
    }
  }

  schemas = {
    bronze = "Vendor-shaped external Delta tables written by the ingestion jobs."
    silver = "Cleaned and typed models built by dbt; may carry vendor IDs."
    gold   = "Vendor-neutral facts and dimensions built by dbt; serves the dashboard, metric views and agent."
  }

  is_dev = local.env == "dev"
}

data "databricks_current_metastore" "this" {}
