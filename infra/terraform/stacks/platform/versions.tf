terraform {
  required_version = ">= 1.9"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    azapi = {
      source  = "Azure/azapi"
      version = "~> 2.0"
    }
  }

  # Partial configuration: storage account, container and key are supplied at init time
  # by tf.sh from envs/<env>/backend.hcl, so one stack serves every environment.
  backend "azurerm" {
    use_azuread_auth = true
  }
}

provider "azurerm" {
  # subscription_id comes from ARM_SUBSCRIPTION_ID so no ID is committed.
  features {}
  storage_use_azuread = true
}

provider "azapi" {}
