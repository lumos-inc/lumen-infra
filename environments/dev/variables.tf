variable "environment" {
  description = "Environment name, used in resource names and tags."
  type        = string
}

variable "validate_file_image_tag" {
  description = "Tag of the lumen/validate-file/stable image the function is created with. Later versions are deployed by CI."
  type        = string
}
