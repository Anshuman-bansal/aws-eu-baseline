variable "name_prefix" {
  description = "Prefix for the boundary policy name."
  type        = string
}

variable "allowed_regions" {
  description = "Regions where CI roles may call regional APIs."
  type        = list(string)
  default     = ["eu-central-1", "eu-west-1"]

  validation {
    condition     = alltrue([for r in var.allowed_regions : startswith(r, "eu-")])
    error_message = "Only EU regions are allowed."
  }
}
