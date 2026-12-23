data "aws_caller_identity" "current" {}

locals {
  boundary_name = "${var.name_prefix}-eu-boundary"
  # Built from parts so the policy can refer to itself.
  boundary_arn = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:policy/${local.boundary_name}"

  # These services are global or answer from us-east-1, so a region deny
  # would break them. Everything else must use an allowed region.
  global_services = [
    "account:*",
    "budgets:*",
    "ce:*",
    "cloudfront:*",
    "health:*",
    "iam:*",
    "organizations:*",
    "route53:*",
    "sts:*",
    "support:*",
  ]
}

# One setting for the whole account: no S3 bucket can be made public.
resource "aws_s3_account_public_access_block" "this" {
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Attached to the CI roles. A boundary grants nothing by itself. It caps what
# the role's own policies can do.
resource "aws_iam_policy" "boundary" {
  name        = local.boundary_name
  description = "Keeps CI roles in EU regions and stops them removing this boundary."

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "AllowAll"
        Effect   = "Allow"
        Action   = "*"
        Resource = "*"
      },
      {
        Sid       = "DenyOutsideEuRegions"
        Effect    = "Deny"
        NotAction = local.global_services
        Resource  = "*"
        Condition = { StringNotEquals = { "aws:RequestedRegion" = var.allowed_regions } }
      },
      {
        Sid      = "DenyChangingThisBoundary"
        Effect   = "Deny"
        Action   = ["iam:CreatePolicyVersion", "iam:DeletePolicy", "iam:DeletePolicyVersion", "iam:SetDefaultPolicyVersion"]
        Resource = local.boundary_arn
      },
      {
        Sid      = "DenyRemovingBoundaries"
        Effect   = "Deny"
        Action   = ["iam:DeleteRolePermissionsBoundary", "iam:DeleteUserPermissionsBoundary"]
        Resource = "*"
      },
      {
        # Otherwise CI could create a new role with no boundary and use it.
        Sid       = "DenyNewRolesWithoutThisBoundary"
        Effect    = "Deny"
        Action    = ["iam:CreateRole", "iam:PutRolePermissionsBoundary"]
        Resource  = "*"
        Condition = { StringNotEquals = { "iam:PermissionsBoundary" = local.boundary_arn } }
      },
      {
        Sid      = "DenyIamUsersAndKeys"
        Effect   = "Deny"
        Action   = ["iam:CreateUser", "iam:CreateAccessKey", "iam:CreateLoginProfile"]
        Resource = "*"
      },
    ]
  })
}
