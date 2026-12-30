data "aws_ecr_repository" "validate_file" {
  name = "lumen/validate-file/stable"
}

module "validate_file" {
  source = "../../modules/lambda-image"

  name      = "lumen-validate-file-${var.environment}"
  image_uri = "${data.aws_ecr_repository.validate_file.repository_url}:${var.validate_file_image_tag}"

  tags = {
    environment = var.environment
    lab         = "1.1-02"
  }
}
