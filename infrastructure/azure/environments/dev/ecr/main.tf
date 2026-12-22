
module "ecr" {
  source = "../../../modules/ecr"

  repositories = var.repositories

  environment = var.environment
}
