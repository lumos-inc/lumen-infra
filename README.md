# lumen-infra

Shared AWS infrastructure for the Lumen project, managed with Terraform.

## Stacks

| Folder | What it manages | State key |
|---|---|---|
| `bootstrap/` | The S3 bucket that stores Terraform state for every Lumen stack | `bootstrap/terraform.tfstate` |

Each stack is a separate Terraform root with its own state file in the same bucket.

## Conventions

- Region: `us-east-1`
- Naming: `lumen-<thing>`
- Tags on every resource (via provider `default_tags`): `project=lumen`, `managed_by=terraform`, `repo=lumen-infra`
- Terraform `>= 1.11`, AWS provider `~> 6.0`

## Remote state

- Bucket: `lumen-tfstate-<ACCOUNT_ID>`
- Locking: S3-native lock file (`use_lockfile = true`); no DynamoDB table
- Bucket settings: versioning on, SSE-S3 encryption, all public access blocked, TLS-only bucket policy, old state versions expire after 90 days
- The bucket has `prevent_destroy` set, so Terraform refuses to delete it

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

## Working locally

Prerequisites: Terraform 1.11+, AWS CLI, and an AWS profile for an IAM admin user (never root).

```bash
export AWS_PROFILE=lumen
cd bootstrap
terraform init
terraform fmt -recursive
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

Always apply a saved plan so what runs is exactly what was reviewed.

## Rules

- Do not edit Terraform-managed resources in the AWS console; use the console to inspect only.
- Commit `.terraform.lock.hcl`. Never commit `.terraform/`, `*.tfstate`, or plan files.
- No credentials in code or tfvars. Authentication comes from the environment.

## How the bootstrap stack was created

The state bucket cannot hold its own state before it exists, so it was created once with local state and then migrated:

1. `terraform apply` with no backend block (local state).
2. Added the `backend "s3"` block.
3. `terraform init -migrate-state`.

This only needs repeating if the account is rebuilt from scratch.
