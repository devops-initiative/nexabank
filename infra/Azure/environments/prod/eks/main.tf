module "vpc" {
  source             = "../../../modules/vpc"
  name               = "nexabank-prod"
  environment        = "prod"
  cidr               = "10.30.0.0/16"
  single_nat_gateway = false
}
module "eks" {
  source              = "../../../modules/eks"
  cluster_name        = var.cluster_name
  environment         = "prod"
  subnet_ids          = module.vpc.private_subnet_ids
  kubernetes_version  = var.kubernetes_version
  desired_size        = 3
  min_size            = 2
  max_size            = 6
  instance_types      = ["t3.large"]
  public_access_cidrs = ["0.0.0.0/0"]
}
