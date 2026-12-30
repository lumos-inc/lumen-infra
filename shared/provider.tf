provider "aws" {
  region = "us-east-1"

  default_tags {
    tags = {
      project    = "lumen"
      managed_by = "terraform"
      repo       = "lumen-infra"
    }
  }
}