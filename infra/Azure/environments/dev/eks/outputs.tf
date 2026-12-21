output "cluster_name" { value = module.eks.cluster_name }
output "cluster_endpoint" { value = module.eks.cluster_endpoint }
output "cluster_certificate_authority" {
  value     = module.eks.cluster_certificate_authority
  sensitive = true
}
output "node_group_name" { value = module.eks.node_group_name }
output "oidc_provider_arn" { value = module.eks.oidc_provider_arn }
output "oidc_issuer" { value = module.eks.oidc_issuer }
output "vpc_id" { value = module.vpc.vpc_id }
output "private_subnet_ids" { value = module.vpc.private_subnet_ids }
output "load_balancer_controller_role_arn" { value = module.eks.load_balancer_controller_role_arn }
output "cluster_autoscaler_role_arn" { value = module.eks.cluster_autoscaler_role_arn }
