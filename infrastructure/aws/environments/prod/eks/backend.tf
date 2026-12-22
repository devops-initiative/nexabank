terraform {
  backend "s3" {
    bucket       = "nexabank-terraform-state-dev-2026"
    key          = "prod/eks/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}
