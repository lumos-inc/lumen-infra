# bootstrap

Foundation stack: Terraform remote state and GitHub Actions OIDC so every other stack can plan/apply safely.

**State key:** `bootstrap/terraform.tfstate`

## What it manages

| Resource | Purpose |
|---|---|
| S3 `lumen-tfstate-<ACCOUNT_ID>` | Remote state for all stacks (versioning, SSE-S3, BucketOwnerEnforced, public access blocked, TLS-only, 90-day noncurrent expiry, `prevent_destroy`) |
| IAM OIDC provider | `token.actions.githubusercontent.com` |
| `lumen-infra-ci-plan` | Assumed on pull requests — `ReadOnlyAccess` + write `*.tflock` in the state bucket |
| `lumen-infra-ci-apply` | Assumed on pushes to `main` — `AdministratorAccess` |

## Outputs

- `state_bucket` — S3 bucket name
- `ci_role_arns` — map of `plan` / `apply` role ARNs (set as repo variables `AWS_PLAN_ROLE_ARN` / `AWS_APPLY_ROLE_ARN`)

## OIDC subjects

This repo uses GitHub **immutable subjects** (`use_immutable_subject`). Trust `sub` values must match:

`repo:lumos-inc@<owner_id>/lumen-infra@<repo_id>:…`

not `repo:lumos-inc/lumen-infra:…`. Check with:

```bash
gh api repos/lumos-inc/lumen-infra/actions/oidc/customization/sub
```

## Local usage

```bash
export AWS_PROFILE=lumen
cd bootstrap
terraform init
terraform plan -out=tfplan
terraform apply tfplan
```

## First-time creation

The state bucket cannot hold its own state before it exists:

1. `terraform apply` with no backend block (local state).
2. Add the `backend "s3"` block.
3. `terraform init -migrate-state`.

Repeat only if the account is rebuilt from scratch.
