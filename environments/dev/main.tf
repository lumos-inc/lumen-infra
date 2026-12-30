data "aws_caller_identity" "current" {}

data "aws_ecr_repository" "validate_file" {
  name = "lumen/validate-file/stable"
}


# Data buckets
resource "aws_s3_bucket" "raw" {
  bucket = "lumen-raw"

  lifecycle {
    prevent_destroy = true
  }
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

resource "aws_lambda_permission" "s3_invoke" {
  statement_id   = "s3-invoke"
  action         = "lambda:InvokeFunction"
  function_name  = module.validate_file.function_name
  principal      = "s3.amazonaws.com"
  source_arn     = aws_s3_bucket.raw.arn
  source_account = data.aws_caller_identity.current.account_id
}

resource "aws_s3_bucket_notification" "notification" {
  bucket = aws_s3_bucket.raw.id
  lambda_function {
    lambda_function_arn = module.validate_file.function_arn
    events              = ["s3:ObjectCreated:*"]
    filter_prefix       = "files/daily_sales/"
    filter_suffix       = ".jsonl"
  }
  depends_on = [aws_lambda_permission.s3_invoke]
}