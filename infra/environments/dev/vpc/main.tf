
module "vpc" {
  source = "../../../modules/vpc"

  name               = var.name
  environment        = var.environment
  cidr               = var.cidr
  az_count           = var.az_count
  single_nat_gateway = var.single_nat_gateway
}

