# platform

Shared platform stack: account-wide AWS services reused by Lumen apps. Apply `bootstrap` first so remote state exists.

**State key:** `platform/terraform.tfstate`

## What it manages

| Resource | Details |
|---|---|
| ECR `lumen/ingestion` | Images for ingestion workloads; immutable tags, scan on push, AES256 |
| Lifecycle policy | Expire untagged images after 7 days; keep the 10 most recent images |

Application/Lambda code is not in this repo — only the registry those images are pushed to.

## Outputs

- `aws_ecr_repository_urls` — map of repository name → URL

## Extending

Add another ECR repo by extending the set in `ecr.tf`:

```hcl
locals {
  ecr_repositories = toset([
    "lumen/ingestion",
    "lumen/<service>",
  ])
}
```

## Local usage

```bash
export AWS_PROFILE=lumen
cd platform
terraform init
terraform plan -out=tfplan
terraform apply tfplan
```
