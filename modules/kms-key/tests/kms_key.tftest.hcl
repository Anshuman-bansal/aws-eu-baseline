mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "111122223333"
    }
  }
}

variables {
  alias           = "test/unit"
  description     = "unit test key"
  admin_role_arns = ["arn:aws:iam::111122223333:role/platform-admin"]
}

run "rotation_and_alias" {
  command = plan

  assert {
    condition     = aws_kms_key.this.enable_key_rotation
    error_message = "Key rotation must be enabled."
  }

  assert {
    condition     = aws_kms_alias.this.name == "alias/test/unit"
    error_message = "The module should add the alias/ prefix."
  }
}

run "root_and_admins_only_by_default" {
  command = plan

  assert {
    condition     = length(jsondecode(aws_kms_key.this.policy).Statement) == 2
    error_message = "Without service principals the policy has two statements."
  }

  assert {
    condition     = jsondecode(aws_kms_key.this.policy).Statement[0].Principal.AWS == "arn:aws:iam::111122223333:root"
    error_message = "The first statement should delegate to IAM in this account."
  }

  assert {
    condition     = jsondecode(aws_kms_key.this.policy).Statement[1].Principal.AWS[0] == "arn:aws:iam::111122223333:role/platform-admin"
    error_message = "The admin statement should name exactly the admin roles."
  }
}

run "service_statement_is_scoped_to_account" {
  command = plan

  variables {
    service_principals = ["cloudtrail.amazonaws.com"]
  }

  assert {
    condition     = jsondecode(aws_kms_key.this.policy).Statement[2].Principal.Service == ["cloudtrail.amazonaws.com"]
    error_message = "The service statement should list the given services."
  }

  assert {
    condition     = jsondecode(aws_kms_key.this.policy).Statement[2].Condition.StringEquals["aws:SourceAccount"] == "111122223333"
    error_message = "Services may only use the key on behalf of this account."
  }
}

run "rejects_alias_prefix" {
  command = plan

  variables {
    alias = "alias/test"
  }

  expect_failures = [var.alias]
}
