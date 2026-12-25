output "state_bucket" {
  description = "S3 bucket used for Terraform remote state"
  value       = aws_s3_bucket.tfstate.id
}

output "ci_role_arns" {
  description = "IAM role ARNs assumed by GitHub Actions (plan / apply)"
  value       = { for name, role in aws_iam_role.ci : name => role.arn }
}
