module "github_oidc" {
  source            = "../../../modules/github_oidc"
  role_name         = "nexabank-github-actions-prod"
  github_repository = var.github_repository
  allowed_branches  = ["main"]
  environment       = "prod"
}
