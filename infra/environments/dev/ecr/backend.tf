terraform {
  backend "s3" {
    bucket       = "nexabank-terraform-state-dev"
    key          = "dev/ecr/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}
