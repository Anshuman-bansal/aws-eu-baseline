mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "111122223333"
    }
  }
}

variables {
  name_prefix = "test"
}

run "region_deny" {
  command = plan

  assert {
    condition     = jsondecode(aws_iam_policy.boundary.policy).Statement[1].Condition.StringNotEquals["aws:RequestedRegion"] == ["eu-central-1", "eu-west-1"]
    error_message = "The region deny must use exactly the allowed regions."
  }

  assert {
    condition     = contains(jsondecode(aws_iam_policy.boundary.policy).Statement[1].NotAction, "iam:*")
    error_message = "IAM is global and must be exempt from the region deny."
  }

  assert {
    condition     = !contains(jsondecode(aws_iam_policy.boundary.policy).Statement[1].NotAction, "kms:*")
    error_message = "Regional services such as KMS must not be exempt."
  }
}

run "boundary_protects_itself" {
  command = plan

  assert {
    condition     = jsondecode(aws_iam_policy.boundary.policy).Statement[2].Resource == "arn:aws:iam::111122223333:policy/test-eu-boundary"
    error_message = "The boundary must deny edits to itself."
  }

  assert {
    condition     = jsondecode(aws_iam_policy.boundary.policy).Statement[4].Condition.StringNotEquals["iam:PermissionsBoundary"] == "arn:aws:iam::111122223333:policy/test-eu-boundary"
    error_message = "New roles must carry this same boundary."
  }
}

run "no_iam_users_or_keys" {
  command = plan

  assert {
    condition     = contains(jsondecode(aws_iam_policy.boundary.policy).Statement[5].Action, "iam:CreateUser")
    error_message = "CI must not create IAM users."
  }

  assert {
    condition     = contains(jsondecode(aws_iam_policy.boundary.policy).Statement[5].Action, "iam:CreateAccessKey")
    error_message = "CI must not create access keys."
  }
}

run "rejects_non_eu_region" {
  command = plan

  variables {
    allowed_regions = ["eu-central-1", "us-east-1"]
  }

  expect_failures = [var.allowed_regions]
}
