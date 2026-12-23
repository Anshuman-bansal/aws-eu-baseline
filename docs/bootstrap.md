# Bootstrapping the state backend

`bootstrap/` creates the S3 bucket and KMS key that every other unit stores
its state in. It runs once per account, by a human with admin rights, before
anything in `live/`.

## Before you start

- Credentials for the target account with an admin role. IAM Identity Center
  or an assumed role both work. Do not use root user or IAM user access keys.
- The roles in `admin_role_arns` already exist. KMS checks every principal in
  a key policy when the key is created.

## 1. Create the bucket and key with local state

```bash
cd bootstrap
cp terraform.tfvars.example terraform.tfvars   # edit the values
terraform init
terraform plan -out=bootstrap.tfplan
terraform apply bootstrap.tfplan
```

The state now lives in `bootstrap/terraform.tfstate` on your machine.

## 2. Move the bootstrap state into the bucket

```bash
terraform output -raw backend_hcl > backend.hcl
printf 'terraform {\n  backend "s3" {}\n}\n' > backend.tf
terraform init -migrate-state -backend-config=backend.hcl
```

Answer `yes` when Terraform asks to copy the state. Check that
`terraform plan` shows no changes, then delete the local copy:

```bash
rm -f terraform.tfstate terraform.tfstate.backup
```

`backend.tf` and `backend.hcl` contain no secrets. Commit both, so the next
person runs bootstrap against the remote state and not a new, empty local
one.

## 3. Check live/ points at the same bucket

`live/prod/account.hcl` builds the bucket name and key alias from
`name_prefix`, `account_id` and `state_region`. If you changed `name_prefix`
in tfvars, change it there too. Compare:

```bash
terraform output state_bucket
terraform output state_kms_alias_arn
```

`live/root.hcl` sets `disable_bucket_update = true`. Without it, Terragrunt
compares the bucket with its own defaults and offers to change it, and in
CI it would say yes. The bucket settings belong to `bootstrap/` only.

## Things that go wrong

| Symptom | Cause |
|---|---|
| `MalformedPolicyDocumentException ... invalid principals` | A role in `admin_role_arns` does not exist yet. |
| `BucketAlreadyExists` | Bucket names are global. The account ID in the name normally prevents this, so check `account_id`. |
| `AccessDenied` on `PutObject` during migrate | Your role has no `kms:GenerateDataKey` on the state key in its IAM policy. |
