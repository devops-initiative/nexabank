terraform {
  backend "s3" {
    bucket       = "nexabank-terraform-state-prod"
    key          = "prod/oidc/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}
