mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "111122223333"
    }
  }

  mock_data "aws_region" {
    defaults = {
      region = "eu-central-1"
    }
  }

  mock_resource "aws_s3_bucket" {
    defaults = {
      arn = "arn:aws:s3:::test-cloudtrail-111122223333-eu-central-1"
    }
  }

  mock_resource "aws_kms_key" {
    defaults = {
      arn = "arn:aws:kms:eu-central-1:111122223333:key/11111111-2222-3333-4444-555555555555"
    }
  }
}

variables {
  name_prefix     = "test"
  admin_role_arns = ["arn:aws:iam::111122223333:role/platform-admin"]
}

run "trail_settings" {
  assert {
    condition     = aws_cloudtrail.this.is_multi_region_trail && aws_cloudtrail.this.include_global_service_events
    error_message = "The trail must cover every region and global services like IAM."
  }

  assert {
    condition     = aws_cloudtrail.this.enable_log_file_validation
    error_message = "Log file validation must be on."
  }

  assert {
    condition     = aws_cloudtrail.this.kms_key_id == module.key.key_arn
    error_message = "The trail must encrypt with the module's key."
  }
}

run "cloudtrail_writes_only_to_this_account_prefix" {
  assert {
    condition     = jsondecode(aws_s3_bucket_policy.trail.policy).Statement[1].Resource == "arn:aws:s3:::test-cloudtrail-111122223333-eu-central-1/AWSLogs/111122223333/*"
    error_message = "CloudTrail may only write under this account's AWSLogs prefix."
  }

  assert {
    condition     = jsondecode(aws_s3_bucket_policy.trail.policy).Statement[1].Condition.StringEquals["aws:SourceArn"] == "arn:aws:cloudtrail:eu-central-1:111122223333:trail/test-account-trail"
    error_message = "Only this trail may write to the bucket."
  }
}

run "rejects_short_retention" {
  command = plan

  variables {
    retention_days = 30
  }

  expect_failures = [var.retention_days]
}
