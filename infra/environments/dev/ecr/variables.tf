variable "repositories" {
  description = "ECR repositories to create"
  type        = set(string)
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}