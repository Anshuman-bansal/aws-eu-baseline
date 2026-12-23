mock_provider "aws" {
  mock_data "aws_region" {
    defaults = {
      region = "eu-west-1"
    }
  }
}

variables {
  name_prefix = "test"
}

run "ebs_encrypted_and_imds_v2_required" {
  command = plan

  assert {
    condition     = aws_ebs_encryption_by_default.this.enabled
    error_message = "EBS encryption by default must be on."
  }

  assert {
    condition     = aws_ec2_instance_metadata_defaults.this.http_tokens == "required"
    error_message = "IMDSv2 must be the account default."
  }
}

run "no_public_snapshots_or_images" {
  command = plan

  assert {
    condition     = aws_ebs_snapshot_block_public_access.this.state == "block-all-sharing"
    error_message = "Public snapshot sharing must be blocked."
  }

  assert {
    condition     = aws_ec2_image_block_public_access.this.state == "block-new-sharing"
    error_message = "Public AMI sharing must be blocked."
  }
}

run "analyzer_named_per_region" {
  command = plan

  assert {
    condition     = aws_accessanalyzer_analyzer.account.analyzer_name == "test-eu-west-1"
    error_message = "The analyzer name should include the region."
  }
}
