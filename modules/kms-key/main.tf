data "aws_caller_identity" "current" {}

locals {
  account_id = data.aws_caller_identity.current.account_id

  # Same as the AWS default key policy: IAM policies in this account decide
  # who can use the key. Without it, roles like the CI plan role could not
  # even describe the key.
  root_statement = {
    Sid       = "EnableIamPolicies"
    Effect    = "Allow"
    Principal = { AWS = "arn:aws:iam::${local.account_id}:root" }
    Action    = "kms:*"
    Resource  = "*"
  }

  # Named admins keep control of the key even if someone tightens IAM later.
  admin_statement = {
    Sid       = "KeyAdministrators"
    Effect    = "Allow"
    Principal = { AWS = var.admin_role_arns }
    Action = [
      "kms:CancelKeyDeletion",
      "kms:Create*",
      "kms:Delete*",
      "kms:Describe*",
      "kms:Disable*",
      "kms:Enable*",
      "kms:Get*",
      "kms:List*",
      "kms:Put*",
      "kms:Revoke*",
      "kms:RotateKeyOnDemand",
      "kms:ScheduleKeyDeletion",
      "kms:TagResource",
      "kms:UntagResource",
      "kms:Update*",
    ]
    Resource = "*"
  }

  # For AWS services that encrypt on our behalf (CloudTrail, Budgets, ...).
  # aws:SourceAccount stops another account's trail or budget from using it.
  service_statement = {
    Sid       = "AllowAwsServices"
    Effect    = "Allow"
    Principal = { Service = var.service_principals }
    Action    = ["kms:Decrypt", "kms:DescribeKey", "kms:GenerateDataKey*"]
    Resource  = "*"
    Condition = {
      StringEquals = { "aws:SourceAccount" = local.account_id }
    }
  }

  policy_with_services = jsonencode({
    Version   = "2012-10-17"
    Statement = [local.root_statement, local.admin_statement, local.service_statement]
  })

  policy_without_services = jsonencode({
    Version   = "2012-10-17"
    Statement = [local.root_statement, local.admin_statement]
  })
}

resource "aws_kms_key" "this" {
  description             = var.description
  enable_key_rotation     = true
  deletion_window_in_days = 30
  policy                  = length(var.service_principals) > 0 ? local.policy_with_services : local.policy_without_services
}

resource "aws_kms_alias" "this" {
  name          = "alias/${var.alias}"
  target_key_id = aws_kms_key.this.key_id
}
