variable "environment" {
  description = "Environment name: dev, test or prod."
  type        = string

  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "environment must be dev, test or prod."
  }
}

variable "storage_account_name" {
  description = "Override for the lake storage account name if stpitch<env> is taken globally."
  type        = string
  default     = null
}

variable "soft_delete_retention_days" {
  description = "Days deleted blobs and containers stay recoverable."
  type        = number
  default     = 7
}

variable "raw_retention_days" {
  description = "Days raw JSON is kept before deletion. Bronze keeps the data either way."
  type        = number
  default     = 365
}

variable "monthly_budget_usd" {
  description = "Monthly budget alert threshold for this environment's resource group."
  type        = number
}

variable "budget_start_date" {
  description = "First day of the first budget month, RFC3339 (must be the 1st of a month)."
  type        = string
  default     = "2026-12-01T00:00:00Z"
}

variable "budget_contact_email" {
  description = "Email for budget alerts. Set via TF_VAR_budget_contact_email or a gitignored *.auto.tfvars, never committed. Null skips the budget."
  type        = string
  default     = null
  sensitive   = true
}
