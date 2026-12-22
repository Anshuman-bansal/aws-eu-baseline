output "state_bucket" {
  description = "Name of the state bucket. live/prod/account.hcl builds the same name; check they match."
  value       = aws_s3_bucket.state.id
}

output "state_kms_alias_arn" {
  description = "Alias ARN of the state key. live/prod/account.hcl builds the same value."
  value       = module.state_key.alias_arn
}

output "backend_hcl" {
  description = "Backend settings for moving the bootstrap state into the bucket. See docs/bootstrap.md."
  value       = <<-EOT
    bucket       = "${aws_s3_bucket.state.id}"
    key          = "bootstrap/terraform.tfstate"
    region       = "${var.region}"
    encrypt      = true
    kms_key_id   = "${module.state_key.alias_arn}"
    use_lockfile = true
  EOT
}
