terraform {
  backend "s3" {
    bucket       = "nexabank-terraform-state-test"
    key          = "test/eks/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}
