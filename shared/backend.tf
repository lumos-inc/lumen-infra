terraform {
  backend "s3" {
    bucket       = "lumen-tfstate-300390308586"
    key          = "platform/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}