# lumen-infra

Shared AWS infrastructure for the Lumen project, managed with Terraform.

Stack-specific docs live next to the code: [`bootstrap/README.md`](bootstrap/README.md), [`shared/README.md`](shared/README.md), [`modules/lambda-image/README.md`](modules/lambda-image/README.md).

## Layout

| Folder | What it manages | State key |
|---|---|---|
| [`bootstrap/`](bootstrap/) | Remote state bucket + GitHub Actions OIDC provider and CI roles | `bootstrap/terraform.tfstate` |
| [`shared/`](shared/) | Account-wide resources: ECR repositories and service CI roles | `platform/terraform.tfstate` (the folder's old name; do not change) |
| [`environments/dev/`](environments/dev/) | Dev environment: the `lumen-validate-file-dev` Lambda function | `environments/dev/terraform.tfstate` |
| [`modules/lambda-image/`](modules/lambda-image/) | Reusable module for container-image Lambda functions | none (not a root) |

Each stack (every folder except `modules/`) is a separate Terraform root with its own state file in the same bucket. Apply `bootstrap` first so remote state and CI roles exist, then `shared`, then `environments/dev`, which uses the ECR repositories from `shared`.

Keep foundation concerns in `bootstrap/`, shared reusable AWS services in `shared/`, per-environment resources in `environments/<environment>/`, and introduce a new root only when a domain needs its own lifecycle or blast radius. Document each stack in that folder’s `README.md`.

## Conventions

- Region: `us-east-1`
- Naming: `lumen-<thing>` (ECR repos use `lumen/<service>`)
- Tags on every resource (via provider `default_tags`): `project=lumen`, `managed_by=terraform`, `repo=lumen-infra`
- Terraform `>= 1.11`, AWS provider `~> 6.0`

## Remote state

- Bucket: `lumen-tfstate-<ACCOUNT_ID>`
- Locking: S3-native lock file (`use_lockfile = true`); no DynamoDB table

A new stack uses the same bucket with its own key:

```hcl
terraform {
  backend "s3" {
    bucket       = "lumen-tfstate-<ACCOUNT_ID>"
    key          = "<stack>/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

## CI

The workflow (`.github/workflows/terraform.yml`) plans all stacks on PRs and applies them in order on push to `main`, using OIDC roles from bootstrap (`AWS_PLAN_ROLE_ARN` / `AWS_APPLY_ROLE_ARN`). Details: [`bootstrap/README.md`](bootstrap/README.md).

## Working locally

Prerequisites: Terraform 1.11+, AWS CLI, and an AWS profile for an IAM admin user (never root).

```bash
export AWS_PROFILE=lumen

terraform fmt -recursive

for stack in bootstrap shared environments/dev; do
  terraform -chdir="$stack" init
  terraform -chdir="$stack" validate
  terraform -chdir="$stack" plan -out=tfplan
  terraform -chdir="$stack" apply tfplan
done
```

Always apply a saved plan so what runs is exactly what was reviewed.

## Rules

- Do not edit Terraform-managed resources in the AWS console; use the console to inspect only.
- Commit `.terraform.lock.hcl`. Never commit `.terraform/`, `*.tfstate`, or plan files.
- No credentials in code or tfvars. Authentication comes from the environment (local) or OIDC (CI).
