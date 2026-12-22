# ---------------------------------------------------------------------------
# Catalog and schemas
# ---------------------------------------------------------------------------
# The catalog's managed tables (silver, gold) live in this environment's own lake rather
# than the workspace's default storage, so data stays in one storage account per
# environment and survives a workspace rebuild.

resource "databricks_catalog" "env" {
  name           = local.names.catalog
  comment        = "Football-Analytics ${local.env} catalog. Managed by Terraform."
  storage_root   = local.external_locations.catalog.url
  isolation_mode = "ISOLATED"

  properties = {
    environment = local.env
    project     = "pitch"
  }

  depends_on = [databricks_workspace_binding.external_location]
}

resource "databricks_workspace_binding" "catalog" {
  securable_name = databricks_catalog.env.name
  securable_type = "catalog"
  workspace_id   = local.platform.workspace_id
}

resource "databricks_schema" "layer" {
  for_each = local.schemas

  catalog_name = databricks_catalog.env.name
  name         = each.key
  comment      = each.value

  depends_on = [databricks_workspace_binding.catalog]
}
