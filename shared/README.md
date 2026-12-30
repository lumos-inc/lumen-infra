# shared

Shared stack: account-wide AWS services reused by Lumen apps. Apply `bootstrap` first so remote state and the GitHub OIDC provider exist.

**State key:** `platform/terraform.tfstate` (kept from when this folder was named `platform/`; do not change it, or Terraform will look for a new, empty state)

## What it manages

### ECR

One repository per service × stage (`lumen/<service>/<stage>`):

| Stage | Mutability | Lifecycle |
|---|---|---|
| `stable` | IMMUTABLE | Keep last 10 images |
| `pr` | MUTABLE | Expire after 14 days |

Services today: `lumen/ingestion`, `lumen/validate-file`. Scan on push and AES256 on all.

### `lumen-validate-file` CI roles

OIDC roles for `lumos-inc/lumen-validate-file` (looks up bootstrap’s GitHub OIDC provider):

| Role | Who can assume | ECR access |
|---|---|---|
| `lumen-validate-file-ci-stable` | pushes to `main` | `lumen/validate-file/stable` |
| `lumen-validate-file-ci-pr` | pull requests | `lumen/validate-file/pr` |

## Outputs

- `aws_ecr_repository_urls` — map of repository name → URL
- `validate_file_ci_role_arns` — map of `stable` / `pr` → role ARN

## Extending

Add another service by extending the set in `ecr.tf`:

```hcl
locals {
  ecr_repositories = toset([
    "lumen/ingestion",
    "lumen/validate-file",
    "lumen/<service>",
  ])
}
```

That creates both `/stable` and `/pr` repos automatically.

## Local usage

```bash
export AWS_PROFILE=lumen
cd shared
terraform init
terraform plan -out=tfplan
terraform apply tfplan
```
