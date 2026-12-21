output "github_actions_role_arn" {
  description = "Role ARN configured for GitHub Actions OIDC."
  value       = module.github_oidc.role_arn
}
