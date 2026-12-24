# Applied by a human admin only. The boundary denies changes to itself, so the
# CI apply role cannot update this unit. The apply workflow skips it.

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "${get_repo_root()}//modules/account-guardrails"
}

inputs = {
  allowed_regions = include.root.locals.account.allowed_regions
}
