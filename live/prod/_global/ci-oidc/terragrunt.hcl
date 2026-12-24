include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "${get_repo_root()}//modules/ci-oidc"
}

dependency "account_guardrails" {
  config_path = "../account-guardrails"

  # Lets validate and plan work before the boundary exists.
  mock_outputs = {
    boundary_policy_arn = "arn:aws:iam::111122223333:policy/mock-eu-boundary"
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
}

inputs = {
  github_repository   = include.root.locals.account.github_repository
  boundary_policy_arn = dependency.account_guardrails.outputs.boundary_policy_arn
  state_bucket_arn    = "arn:aws:s3:::${include.root.locals.account.state_bucket}"
  state_kms_key_alias = "alias/${include.root.locals.account.name_prefix}/tfstate"
}
