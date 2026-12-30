output "validate_file_function_name" {
  description = "Name of the validate-file Lambda function"
  value       = module.validate_file.function_name
}

output "validate_file_function_arn" {
  description = "ARN of the validate-file Lambda function"
  value       = module.validate_file.function_arn
}

output "validate_file_role_name" {
  description = "Name of the validate-file execution role"
  value       = module.validate_file.role_name
}
