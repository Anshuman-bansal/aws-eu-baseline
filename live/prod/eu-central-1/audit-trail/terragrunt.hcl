# The trail is multi-region, so it lives in the home region only. There is
# no copy of this unit under eu-west-1.

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "${get_repo_root()}//modules/audit-trail"
}

inputs = {
  admin_role_arns = include.root.locals.account.admin_role_arns
}
