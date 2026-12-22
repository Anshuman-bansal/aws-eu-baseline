variable "account_id" {
  description = "AWS account this state bucket belongs to. The provider refuses to run against any other account."
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.account_id))
    error_message = "account_id must be a 12-digit AWS account ID."
  }
}

variable "region" {
  description = "Home region for the state bucket and key."
  type        = string
  default     = "eu-central-1"

  validation {
    condition     = startswith(var.region, "eu-")
    error_message = "State must stay in an EU region."
  }
}

variable "name_prefix" {
  description = "Short prefix used in the bucket and alias names. Use the same value in live/prod/account.hcl."
  type        = string
}

variable "admin_role_arns" {
  description = "Admin roles that manage the state key. They must exist before apply."
  type        = list(string)
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}
