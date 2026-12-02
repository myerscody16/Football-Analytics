# These values are identifiers, not secrets, but they are tenant-specific: store them as
# GitHub Actions *variables* (not in the repo). See infra/terraform/README.md.

output "ci_client_id" {
  description = "Client ID of the CI app registration. GitHub variable AZURE_CLIENT_ID."
  value       = azuread_application.ci.client_id
}

output "ci_service_principal_object_id" {
  description = "Object ID of the CI service principal."
  value       = azuread_service_principal.ci.object_id
}

output "tenant_id" {
  description = "Entra tenant ID. GitHub variable AZURE_TENANT_ID."
  value       = data.azurerm_client_config.current.tenant_id
}

output "tfstate_storage_account_name" {
  description = "Storage account holding remote state for all other stacks."
  value       = azurerm_storage_account.tfstate.name
}

output "environment_resource_groups" {
  description = "Resource group per environment."
  value       = { for env, rg in azurerm_resource_group.env : env => rg.name }
}
