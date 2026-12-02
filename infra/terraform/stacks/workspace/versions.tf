terraform {
  required_version = ">= 1.9"

  required_providers {
    databricks = {
      source  = "databricks/databricks"
      version = "~> 1.100"
    }
  }

  backend "azurerm" {
    use_azuread_auth = true
  }
}

# Workspace-level provider. Authentication comes from the environment:
#   - locally: DATABRICKS_AUTH_TYPE=azure-cli after `az login`
#   - CI:      DATABRICKS_AUTH_TYPE=github-oidc-azure with ARM_CLIENT_ID / ARM_TENANT_ID
# The host is read from the platform stack's state, which is why the platform and
# workspace are separate stacks: the provider can't be configured from a resource that
# doesn't exist yet in the same plan.
provider "databricks" {
  host                        = local.platform.workspace_url
  azure_workspace_resource_id = local.platform.workspace_resource_id
}
