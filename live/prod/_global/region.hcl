# Account-wide resources (IAM, budgets, S3 account settings) have no region
# of their own. They are managed through the home region.
locals {
  aws_region = "eu-central-1"
}
