variable "name" {
  description = "Function name. The execution role and log group names derive from it."
  type        = string
}

variable "image_uri" {
  description = "Container image the function is created with. Later image changes are deployed by CI, not Terraform."
  type        = string
}

variable "architecture" {
  description = "Instruction set architecture of the image (arm64 or x86_64)."
  type        = string
  default     = "arm64"
}

variable "timeout" {
  description = "Maximum run time of one invocation, in seconds."
  type        = number
  default     = 30
}

variable "memory_size" {
  description = "Memory available to the function, in MB."
  type        = number
  default     = 256
}

variable "environment_variables" {
  description = "Environment variables for the function. No environment block is created when empty."
  type        = map(string)
  default     = {}
}

variable "log_retention_in_days" {
  description = "Number of days to keep the function's logs."
  type        = number
  default     = 14
}

variable "tags" {
  description = "Tags for the role, log group and function, in addition to the provider's default_tags."
  type        = map(string)
  default     = {}
}
