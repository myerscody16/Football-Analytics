terraform {
  required_version = ">= 1.9"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 3.0"
    }
  }

  # Local state on purpose: this stack creates the remote backend everything else uses.
}

provider "azurerm" {
  # subscription_id comes from ARM_SUBSCRIPTION_ID so no ID is committed.
  features {}
  storage_use_azuread = true
}

provider "azuread" {}
