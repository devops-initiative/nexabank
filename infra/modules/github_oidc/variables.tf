variable "role_name" { type = string }
variable "github_repository" { type = string }
variable "allowed_branches" {
  type    = list(string)
  default = ["main"]
}
variable "environment" { type = string }
