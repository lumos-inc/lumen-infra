output "aws_ecr_repository_urls" {
  description = "ECR repository URLs by name"
  value       = { for k, r in aws_ecr_repository.this : k => r.repository_url }
}

output "validate_file_ci_role_arns" {
  value = { for stage, role in aws_iam_role.validate_file_ci : stage => role.arn }
}