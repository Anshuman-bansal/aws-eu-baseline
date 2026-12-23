variable "name_prefix" {
  description = "Prefix for the trail, bucket and key alias."
  type        = string
}

variable "admin_role_arns" {
  description = "Admin roles that manage the CloudTrail KMS key."
  type        = list(string)
}

variable "retention_days" {
  description = "Days before trail log files are deleted from S3."
  type        = number
  default     = 365

  validation {
    condition     = var.retention_days >= 90
    error_message = "Keep trail logs for at least 90 days."
  }
}
