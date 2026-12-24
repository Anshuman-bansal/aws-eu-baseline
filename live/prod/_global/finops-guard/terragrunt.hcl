include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "${get_repo_root()}//modules/finops-guard"
}

inputs = {
  admin_role_arns    = include.root.locals.account.admin_role_arns
  monthly_budget_usd = include.root.locals.account.monthly_budget_usd
  alert_emails       = include.root.locals.account.alert_emails
}
