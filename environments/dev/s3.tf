resource "aws_s3_bucket" "raw" {
  lifecycle {
    prevent_destroy = true
  }
  force_destroy = false
  bucket = "lumen-raw"
}