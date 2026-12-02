# ---------------------------------------------------------------------------
# Storage credential and external locations
# ---------------------------------------------------------------------------

resource "databricks_storage_credential" "lake" {
  name           = local.names.storage_credential
  comment        = "Access connector for the ${local.env} lake. Managed by Terraform."
  isolation_mode = "ISOLATION_MODE_ISOLATED"

  azure_managed_identity {
    access_connector_id = local.platform.access_connector_id
  }
}

resource "databricks_workspace_binding" "storage_credential" {
  securable_name = databricks_storage_credential.lake.name
  securable_type = "storage_credential"
  workspace_id   = local.platform.workspace_id
}

resource "databricks_external_location" "lake" {
  for_each = local.external_locations

  name            = "el_pitch_${local.env}_${each.key}"
  url             = each.value.url
  credential_name = databricks_storage_credential.lake.name
  read_only       = each.value.read_only
  comment         = each.value.comment
  isolation_mode  = "ISOLATION_MODE_ISOLATED"

  depends_on = [databricks_workspace_binding.storage_credential]
}

# Read-only behaviour for raw/ is enforced on the location itself (read_only = true).
resource "databricks_workspace_binding" "external_location" {
  for_each = databricks_external_location.lake

  securable_name = each.value.name
  securable_type = "external_location"
  workspace_id   = local.platform.workspace_id
}
