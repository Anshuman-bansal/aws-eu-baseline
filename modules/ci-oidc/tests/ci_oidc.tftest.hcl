mock_provider "aws" {
  mock_data "aws_kms_alias" {
    defaults = {
      target_key_arn = "arn:aws:kms:eu-central-1:111122223333:key/11111111-2222-3333-4444-555555555555"
    }
  }

  mock_resource "aws_iam_openid_connect_provider" {
    defaults = {
      arn = "arn:aws:iam::111122223333:oidc-provider/token.actions.githubusercontent.com"
    }
  }
}

variables {
  name_prefix         = "test"
  github_repository   = "example-org/aws-eu-baseline"
  boundary_policy_arn = "arn:aws:iam::111122223333:policy/test-eu-boundary"
  state_bucket_arn    = "arn:aws:s3:::test-tfstate-111122223333-eu-central-1"
  state_kms_key_alias = "alias/test/tfstate"
}

run "trust_is_exact" {
  assert {
    condition     = jsondecode(aws_iam_role.plan.assume_role_policy).Statement[0].Condition.StringEquals["token.actions.githubusercontent.com:sub"] == "repo:example-org/aws-eu-baseline:pull_request"
    error_message = "The plan role should trust pull requests of this repo only."
  }

  assert {
    condition     = jsondecode(aws_iam_role.apply.assume_role_policy).Statement[0].Condition.StringEquals["token.actions.githubusercontent.com:sub"] == "repo:example-org/aws-eu-baseline:environment:production"
    error_message = "The apply role should trust the production environment only."
  }
}

run "both_roles_carry_the_boundary" {
  assert {
    condition     = aws_iam_role.plan.permissions_boundary == var.boundary_policy_arn
    error_message = "The plan role must carry the boundary."
  }

  assert {
    condition     = aws_iam_role.apply.permissions_boundary == var.boundary_policy_arn
    error_message = "The apply role must carry the boundary."
  }
}

run "plan_role_writes_only_lock_files" {
  assert {
    condition     = jsondecode(aws_iam_role_policy.plan_state.policy).Statement[1].Resource == "arn:aws:s3:::test-tfstate-111122223333-eu-central-1/*.tflock"
    error_message = "The plan role may write lock files and nothing else in the state bucket."
  }

  assert {
    condition     = jsondecode(aws_iam_role_policy.plan_state.policy).Statement[2].Resource == "arn:aws:kms:eu-central-1:111122223333:key/11111111-2222-3333-4444-555555555555"
    error_message = "KMS access must name the key ARN, not the alias."
  }
}

run "rejects_wildcard_repo" {
  command = plan

  variables {
    github_repository = "example-org/*"
  }

  expect_failures = [var.github_repository]
}
