# 0002: EU region restriction as a permissions boundary, not an SCP

Status: accepted

## Context

I want data and infrastructure in this account to stay in the EU
(`eu-central-1` and `eu-west-1`). The usual way to enforce that is a Service
Control Policy that denies `aws:RequestedRegion` outside an allowed list.

This account is standalone. There is no AWS Organizations management
account, so SCPs are not available.

## Decision

Use an IAM permissions boundary (`modules/account-guardrails`) and attach it
to both GitHub OIDC roles. A boundary grants nothing on its own. It sets the
maximum a role can do, whatever its own policies say.

The boundary has six short statements:

| Statement | What it does |
|---|---|
| `AllowAll` | Lets the role's own policies decide, up to the denies below |
| `DenyOutsideEuRegions` | Denies any call whose region is not in the allowed list, except a short `NotAction` list of global services (IAM, STS, Organizations, Route 53, CloudFront, account, billing, health and support) |
| `DenyChangingThisBoundary` | Denies new versions or deletion of the boundary policy itself |
| `DenyRemovingBoundaries` | Denies taking a boundary off any role or user |
| `DenyNewRolesWithoutThisBoundary` | Denies creating a role unless it carries this same boundary, so CI cannot make an unbounded admin role and switch to it |
| `DenyIamUsersAndKeys` | Denies IAM users, console passwords and access keys, so CI cannot create long-lived credentials |

Global services are exempt because their APIs answer from us-east-1 or have
no region at all. KMS, EC2, S3 and other regional services are not exempt.

## Consequences

- Human administrators are **not** limited. A boundary only applies to the
  roles it is attached to. This gap closes when the account moves into an
  Organization and the region deny becomes an SCP.
- This is a region fence, not a complete answer to privilege escalation. The
  apply role has `AdministratorAccess`, so it could still attach a policy to
  an existing unbounded role (such as a human admin role), pass such a role
  to a service, or run code on compute that already has one. I keep the
  boundary short on purpose so I can explain every line, and I list these
  gaps instead of hiding them.
- `live/prod/_global/account-guardrails` is applied by a human admin. CI
  cannot change the boundary because the boundary denies it. The apply
  workflow skips that unit.
- The first apply of `ci-oidc` is also done by a human, because the CI roles
  do not exist yet.
- `cloudfront:*` and `route53:*` are exempt, so CI could publish through
  CloudFront, which caches at edge locations outside the EU. Any distribution
  that serves personal data needs its own review.

## Moving to Organizations

With a management account, `DenyOutsideEuRegions` moves into an SCP almost
unchanged, with an exemption for a break-glass role so the people who need
to fix the SCP are not locked out. The boundary can stay on the CI roles for
the other statements.
