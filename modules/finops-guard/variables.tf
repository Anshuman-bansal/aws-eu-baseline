variable "name_prefix" {
  description = "Prefix for the topic, budget, monitor and key alias."
  type        = string
}

variable "admin_role_arns" {
  description = "Admin roles that manage the alerts KMS key."
  type        = list(string)
}

variable "monthly_budget_usd" {
  description = "Monthly cost budget for the account. AWS Budgets works in USD."
  type        = number

  validation {
    condition     = var.monthly_budget_usd > 0
    error_message = "Budget must be greater than zero."
  }
}

variable "anomaly_threshold_usd" {
  description = "Minimum total impact, in USD, before an anomaly alert is sent."
  type        = number
  default     = 20
}

variable "alert_emails" {
  description = "Email addresses subscribed to the alerts topic. Each one has to confirm the subscription."
  type        = list(string)
  default     = []
}
