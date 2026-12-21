
variable "resource_group_name" {
  type    = string
  default = "rg-bankapp-dev"
}

variable "location" {
  type    = string
  default = "Central India"
}

variable "key_vault_name" {
  type = string
}

variable "sql_server_name" {
  type = string
}

variable "sql_database_name" {
  type = string
}

variable "sql_username" {
  type      = string
  sensitive = true
}

variable "sql_password" {
  type      = string
  sensitive = true
}

variable "jwt_secret" {
  type      = string
  sensitive = true
}

variable "api_key" {
  type      = string
  sensitive = true
}

variable "backend_environment" {
  type    = string
  default = "production"
}

variable "backend_identity_principal_id" {
  description = "Object ID of the backend application's managed identity"
  type        = string
}
