# These are per-region account settings, so this module is applied once in
# every region I use.

data "aws_region" "current" {}

# New EBS volumes and snapshot copies are encrypted with the AWS managed
# aws/ebs key. I did not use my own key here: service-linked roles (Auto
# Scaling, EKS node groups) can already use aws/ebs, and it costs nothing.
resource "aws_ebs_encryption_by_default" "this" {
  enabled = true
}

resource "aws_ebs_snapshot_block_public_access" "this" {
  state = "block-all-sharing"
}

resource "aws_ec2_image_block_public_access" "this" {
  state = "block-new-sharing"
}

# IMDSv2 only. Hop limit 1 stops containers on an instance from reaching the
# instance role credentials. A launch template can still raise it.
resource "aws_ec2_instance_metadata_defaults" "this" {
  http_tokens                 = "required"
  http_put_response_hop_limit = 1
}

resource "aws_accessanalyzer_analyzer" "account" {
  analyzer_name = "${var.name_prefix}-${data.aws_region.current.region}"
  type          = "ACCOUNT"
}
