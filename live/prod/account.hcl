locals {
  account_id  = "111122223333"
  name_prefix = "platform"

  # Must match what bootstrap/ created. The names are built the same way, so
  # a typo shows up as "bucket does not exist" on the first init.
  state_region        = "eu-central-1"
  state_bucket        = "${local.name_prefix}-tfstate-${local.account_id}-${local.state_region}"
  state_kms_alias_arn = "arn:aws:kms:${local.state_region}:${local.account_id}:alias/${local.name_prefix}/tfstate"

  allowed_regions = ["eu-central-1", "eu-west-1"]

  # Human admin role. It must exist before the first apply.
  admin_role_arns = ["arn:aws:iam::${local.account_id}:role/platform-admin"]

  # Change this to your own owner/repo before the first apply.
  github_repository = "example-org/aws-eu-baseline"

  monthly_budget_usd = 50
  alert_emails       = ["platform-alerts@example.com"]

  tags = {
    Owner       = "platform-team"
    Environment = "prod"
  }
}
