# ---------------------------------------------------------------------------
# Access
# ---------------------------------------------------------------------------
# Owners are whoever applies the stack: the developer in dev, the CI service principal
# in test and prod. These grants add the *other* principal:
#   - dev:       the developer gets everything (owner anyway; explicit for clarity)
#   - test/prod: the developer can browse and read; changes go through CI only
#
# databricks_grants is authoritative for each securable: any grant not listed here is
# removed on apply. Add new principals (Genie, the agent, the dashboard export) here.

locals {
  developer_catalog_privileges = local.is_dev ? ["ALL_PRIVILEGES"] : ["USE_CATALOG", "USE_SCHEMA", "SELECT", "BROWSE"]

  developer_location_privileges = local.is_dev ? ["READ_FILES", "WRITE_FILES", "CREATE_EXTERNAL_TABLE"] : ["READ_FILES"]

  developer_warehouse_permission = local.is_dev ? "CAN_MANAGE" : "CAN_USE"
}

resource "databricks_grants" "catalog" {
  catalog = databricks_catalog.env.name

  grant {
    principal  = var.developer_user_name
    privileges = local.developer_catalog_privileges
  }
}

resource "databricks_grants" "external_location" {
  for_each = databricks_external_location.lake

  external_location = each.value.name

  # The raw location is read-only, so write privileges never apply there.
  grant {
    principal  = var.developer_user_name
    privileges = each.key == "raw" ? ["READ_FILES"] : local.developer_location_privileges
  }
}

resource "databricks_permissions" "warehouse" {
  sql_endpoint_id = databricks_sql_endpoint.this.id

  access_control {
    user_name        = var.developer_user_name
    permission_level = local.developer_warehouse_permission
  }
}
