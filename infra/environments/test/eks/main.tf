module "vpc" {
  source             = "../../../modules/vpc"
  name               = "nexabank-test"
  environment        = "test"
  cidr               = "10.20.0.0/16"
  single_nat_gateway = false
}
module "eks" {
  source              = "../../../modules/eks"
  cluster_name        = var.cluster_name
  environment         = "test"
  subnet_ids          = module.vpc.private_subnet_ids
  kubernetes_version  = var.kubernetes_version
  desired_size        = 2
  min_size            = 1
  max_size            = 5
  instance_types      = ["t3.medium"]
  public_access_cidrs = ["0.0.0.0/0"]
}
