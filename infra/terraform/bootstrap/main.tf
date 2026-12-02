# Bootstrap: one-time setup that everything else depends on.
#
# Creates, with LOCAL state (applied once by a human, from a machine with `az login`):
#   - the remote state storage account used by every other stack
#   - the per-environment resource groups (so CI can be scoped to them, not the subscription)
#   - the CI identity: an Entra app + service principal that GitHub Actions signs in as
#     through OIDC (federated credentials, no client secret)
#
# The local state file holds no secrets (no client secret is created), but it is still
# gitignored. Keep a copy somewhere safe, or re-import if it is lost.

locals {
  environments = toset(["dev", "test", "prod"])

  # CI plans and applies test and prod. Dev is managed from the developer's machine.
  ci_environments = toset(["test", "prod"])

  # Built-in roles CI may assign inside its resource groups.
  ci_assignable_role_ids = [
    "ba92f5b4-2d11-453d-a403-e96b0029c9fe", # Storage Blob Data Contributor
    "2a2b9908-6ea1-4ae2-8e65-a410df84e7d1", # Storage Blob Data Reader
    "4633458b-17de-408a-b874-0445c86b69e6", # Key Vault Secrets User
  ]

  tags = {
    project    = "pitch"
    managed_by = "terraform"
    stack      = "bootstrap"
  }
}

data "azurerm_client_config" "current" {}

# ---------------------------------------------------------------------------
# Remote state storage
# ---------------------------------------------------------------------------

resource "azurerm_resource_group" "tfstate" {
  name     = "rg-pitch-tfstate"
  location = var.location
  tags     = local.tags
}

resource "azurerm_storage_account" "tfstate" {
  name                            = var.tfstate_storage_account_name
  resource_group_name             = azurerm_resource_group.tfstate.name
  location                        = azurerm_resource_group.tfstate.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  shared_access_key_enabled       = false # Entra ID auth only; backends use use_azuread_auth
  tags                            = local.tags

  blob_properties {
    versioning_enabled = true # recover from a corrupted or overwritten state file

    delete_retention_policy {
      days = 14
    }

    container_delete_retention_policy {
      days = 14
    }
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_storage_container" "tfstate" {
  name                  = "tfstate"
  storage_account_id    = azurerm_storage_account.tfstate.id
  container_access_type = "private"
}

# The human running bootstrap needs data-plane access to read/write state blobs.
resource "azurerm_role_assignment" "tfstate_operator" {
  scope                = azurerm_storage_account.tfstate.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = data.azurerm_client_config.current.object_id
}

# ---------------------------------------------------------------------------
# Environment resource groups
# ---------------------------------------------------------------------------

resource "azurerm_resource_group" "env" {
  for_each = local.environments

  name     = "rg-pitch-${each.key}"
  location = var.location
  tags     = merge(local.tags, { environment = each.key })
}

# ---------------------------------------------------------------------------
# CI identity for GitHub Actions (OIDC, no secrets)
# ---------------------------------------------------------------------------

resource "azuread_application" "ci" {
  display_name = "sp-pitch-ci"
  owners       = [data.azurerm_client_config.current.object_id]
}

resource "azuread_service_principal" "ci" {
  client_id = azuread_application.ci.client_id
  owners    = [data.azurerm_client_config.current.object_id]
}

# One federated credential per GitHub environment that may deploy, plus one for pull
# requests so CI can run `terraform plan` on PRs.
resource "azuread_application_federated_identity_credential" "environment" {
  for_each = local.ci_environments

  application_id = azuread_application.ci.id
  display_name   = "github-${each.key}"
  description    = "GitHub Actions deployments to the ${each.key} environment"
  audiences      = ["api://AzureADTokenExchange"]
  issuer         = "https://token.actions.githubusercontent.com"
  subject        = "repo:${var.github_repository}:environment:${each.key}"
}

resource "azuread_application_federated_identity_credential" "pull_request" {
  application_id = azuread_application.ci.id
  display_name   = "github-pull-request"
  description    = "GitHub Actions plans on pull requests"
  audiences      = ["api://AzureADTokenExchange"]
  issuer         = "https://token.actions.githubusercontent.com"
  subject        = "repo:${var.github_repository}:pull_request"
}

# CI can manage resources only inside the test and prod resource groups.
resource "azurerm_role_assignment" "ci_contributor" {
  for_each = local.ci_environments

  scope                = azurerm_resource_group.env[each.key].id
  role_definition_name = "Contributor"
  principal_id         = azuread_service_principal.ci.object_id
}

# The platform stack grants the Databricks access connector access to storage, so CI
# needs to create role assignments, but only in its own resource groups.
# The condition limits CI to assigning or removing only the data-plane roles the stacks
# actually need, so it cannot hand out Owner or Contributor.
resource "azurerm_role_assignment" "ci_rbac_admin" {
  for_each = local.ci_environments

  scope                = azurerm_resource_group.env[each.key].id
  role_definition_name = "Role Based Access Control Administrator"
  principal_id         = azuread_service_principal.ci.object_id
  condition_version    = "2.0"
  condition            = <<-EOT
    (
      (
        !(ActionMatches{'Microsoft.Authorization/roleAssignments/write'})
      )
      OR
      (
        @Request[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {${join(", ", local.ci_assignable_role_ids)}}
      )
    )
    AND
    (
      (
        !(ActionMatches{'Microsoft.Authorization/roleAssignments/delete'})
      )
      OR
      (
        @Resource[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {${join(", ", local.ci_assignable_role_ids)}}
      )
    )
  EOT
}

resource "azurerm_role_assignment" "ci_tfstate" {
  scope                = azurerm_storage_account.tfstate.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azuread_service_principal.ci.object_id
}

# Budgets are created at resource group scope by the platform stack. Reading
# consumption data needs no extra role beyond Contributor on the group.
