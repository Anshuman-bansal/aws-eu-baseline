variable "name_prefix" {
  description = "Prefix for the role names."
  type        = string
}

variable "github_repository" {
  description = "Repository (owner/name) allowed to assume the CI roles."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$", var.github_repository))
    error_message = "Use owner/name, with no wildcards."
  }
}

variable "boundary_policy_arn" {
  description = "Permissions boundary attached to both roles."
  type        = string
}

variable "state_bucket_arn" {
  description = "ARN of the Terraform state bucket."
  type        = string
}

variable "state_kms_key_alias" {
  description = "Alias of the state key, for example alias/platform/tfstate. It is looked up to get the key ARN, because IAM policies cannot use an alias ARN for KMS."
  type        = string
}
