terraform {
  backend "s3" {
    bucket       = "lumen-tfstate-300390308586"
    key          = "environments/dev/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
