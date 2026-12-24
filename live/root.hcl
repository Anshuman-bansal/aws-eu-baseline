# Included by every unit under live/. Paths and functions resolve relative to
# the unit that includes this file, not to this file.

locals {
  account = read_terragrunt_config(find_in_parent_folders("account.hcl")).locals
  region  = read_terragrunt_config(find_in_parent_folders("region.hcl")).locals

  default_tags = merge(local.account.tags, {
    ManagedBy  = "terragrunt"
    Repository = "aws-eu-baseline"
    Unit       = path_relative_to_include()
  })
}

remote_state {
  backend = "s3"

  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }

  config = {
    bucket       = local.account.state_bucket
    key          = "${path_relative_to_include()}/terraform.tfstate"
    region       = local.account.state_region
    encrypt      = true
    kms_key_id   = local.account.state_kms_alias_arn
    use_lockfile = true

    # bootstrap/ owns the bucket settings, so Terragrunt must not change them.
    disable_bucket_update = true
  }
}

generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<-EOF
    provider "aws" {
      region              = "${local.region.aws_region}"
      allowed_account_ids = ["${local.account.account_id}"]

      default_tags {
        tags = ${jsonencode(local.default_tags)}
      }
    }
  EOF
}

# Every module takes name_prefix, so it is set once here.
inputs = {
  name_prefix = local.account.name_prefix
}
