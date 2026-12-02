# Read by the workspace stack through terraform_remote_state.

output "environment" {
  value = var.environment
}

output "resource_group_name" {
  value = data.azurerm_resource_group.env.name
}

output "workspace_resource_id" {
  description = "ARM resource ID of the Databricks workspace."
  value       = azapi_resource.workspace.id
}

output "workspace_url" {
  description = "Workspace URL, e.g. https://adb-123.4.azuredatabricks.net"
  value       = "https://${azapi_resource.workspace.output.properties.workspaceUrl}"
}

output "workspace_id" {
  description = "Numeric Databricks workspace ID, used for Unity Catalog workspace bindings."
  value       = tonumber(azapi_resource.workspace.output.properties.workspaceId)
}

output "storage_account_name" {
  value = azurerm_storage_account.lake.name
}

output "storage_account_id" {
  value = azurerm_storage_account.lake.id
}

output "access_connector_id" {
  description = "Access connector Unity Catalog uses as its storage credential identity."
  value       = azurerm_databricks_access_connector.unity.id
}
