variable "location" {
  description = "Azure region for all project resources."
  type        = string
  default     = "eastus2"
}

variable "github_repository" {
  description = "GitHub repository allowed to sign in as the CI identity, as owner/name."
  type        = string
  default     = "myerscody16/Football-Analytics"
}

variable "tfstate_storage_account_name" {
  description = "Globally unique name for the state storage account. Change only if the default is taken."
  type        = string
  default     = "stpitchtfstate"
}
