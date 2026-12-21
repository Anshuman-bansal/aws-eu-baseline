# 0001: Remote state in S3 with native locking and a KMS key

Status: accepted

## Context

Every unit in `live/` needs remote state that is encrypted, versioned and
locked. The bucket and its key have to exist before any Terragrunt unit can
run, so something has to create them with local state first.

Until Terraform 1.10 the S3 backend needed a DynamoDB table for locking.
Since 1.10 (GA in 1.11) it can lock by writing a `<key>.tflock` object next
to the state file with a conditional write (`use_lockfile = true`).

## Decision

- A small `bootstrap/` root module creates the state bucket and a
  customer-managed KMS key. I apply it once with local state, then move its
  own state into the bucket it just created.
- Locking uses `use_lockfile`. There is no DynamoDB table.
- Terraform `>= 1.11` is required in every module.
- The key policy follows the AWS default shape: the account root gets
  `kms:*`, so IAM policies decide who may use the key, and a short list of
  named admin roles manage it.
- One bucket per account, one state object per unit, keyed by its path
  under `live/`, for example `prod/eu-central-1/audit-trail/terraform.tfstate`
  or `prod/_global/ci-oidc/terraform.tfstate`.

## Consequences

- One less resource to secure and pay for. Lock objects get the bucket's
  encryption and versioning for free.
- A crashed apply leaves a `.tflock` object behind. Recovery is
  `terragrunt force-unlock <id>` from the unit directory. See
  `docs/runbooks.md`.
- Anyone with broad IAM rights in the account (for example
  `AdministratorAccess`) can use the state key. I accept that for a single
  baseline account. A tighter key policy is possible but much harder to read
  and to get right.
- Bootstrap state lives in the same bucket it manages. If the bucket is
  lost, bootstrap is applied again from local state and the resources are
  imported.
