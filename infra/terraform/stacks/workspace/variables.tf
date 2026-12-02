variable "environment" {
  description = "Environment name: dev, test or prod."
  type        = string

  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "environment must be dev, test or prod."
  }
}

variable "tfstate_resource_group_name" {
  description = "Resource group of the remote state storage account (from bootstrap)."
  type        = string
  default     = "rg-pitch-tfstate"
}

variable "tfstate_storage_account_name" {
  description = "Remote state storage account (from bootstrap)."
  type        = string
  default     = "stpitchtfstate"
}

variable "developer_user_name" {
  description = "Developer's Databricks user name (Entra UPN/email). Set via TF_VAR_developer_user_name or a gitignored *.auto.tfvars, never committed."
  type        = string
  sensitive   = true
}

variable "warehouse_size" {
  description = "Serverless SQL warehouse size. 2X-Small is the cheapest."
  type        = string
  default     = "2X-Small"
}

variable "warehouse_auto_stop_mins" {
  description = "Minutes of idle time before the warehouse stops. Lower is cheaper; first query after a stop waits a few seconds."
  type        = number
  default     = 5
}
