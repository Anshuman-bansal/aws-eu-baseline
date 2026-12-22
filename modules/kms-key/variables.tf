variable "alias" {
  description = "Alias name without the alias/ prefix, for example \"platform/tfstate\"."
  type        = string

  validation {
    condition     = !startswith(var.alias, "alias/")
    error_message = "Leave off the alias/ prefix, the module adds it."
  }
}

variable "description" {
  description = "Key description shown in the KMS console."
  type        = string
}

variable "admin_role_arns" {
  description = "IAM roles that administer the key. They must exist before apply."
  type        = list(string)

  validation {
    condition     = length(var.admin_role_arns) > 0
    error_message = "At least one key administrator is required."
  }
}

variable "service_principals" {
  description = "AWS service principals allowed to encrypt with the key, for example [\"cloudtrail.amazonaws.com\"]."
  type        = list(string)
  default     = []
}
