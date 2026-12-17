terraform {
  backend "s3" {
    bucket       = "nnexabank-terraform-state-dev-2026"
    key          = "dev/eks/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}
