
resource "azurerm_resource_group" "main" {
  name     = var.resource_group_name
  location = var.location

  tags = {
    Environment = "Development"
    ManagedBy   = "Terraform"
    Project     = "BankApp"
  }
}
data "azurerm_client_config" "current" {}

resource "azurerm_key_vault" "main" {
  name                = var.key_vault_name
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  tenant_id = data.azurerm_client_config.current.tenant_id

  sku_name = "standard"

  rbac_authorization_enabled = true

  purge_protection_enabled   = true
  soft_delete_retention_days = 90

  public_network_access_enabled = true

  tags = {
    Environment = "Development"
    ManagedBy   = "Terraform"
    Project     = "BankApp"
  }
}

# ---------------------------------------------------------------------------
# Identity for the backend app (created by Terraform, so no hard-coded ID).
# Attach this identity to your backend (App Service / Container App / AKS).
# If your backend already has its own system-assigned identity, delete this
# block and see the note below the backend role assignment.
# ---------------------------------------------------------------------------
resource "azurerm_user_assigned_identity" "backend" {
  name                = "id-bankapp-backend-dev"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  tags = {
    Environment = "Development"
    ManagedBy   = "Terraform"
    Project     = "BankApp"
  }
}

# Backend app can READ secrets (read-only is enough for an app).
resource "azurerm_role_assignment" "backend_keyvault_access" {
  scope                = azurerm_key_vault.main.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.backend.principal_id
}

# Note: for a system-assigned identity, use one of these instead of the
# user-assigned identity above:
#   principal_id = azurerm_linux_web_app.backend.identity[0].principal_id
#   principal_id = azurerm_container_app.backend.identity[0].principal_id

# ---------------------------------------------------------------------------
# Whoever runs "terraform apply" (you, or your pipeline) can CREATE secrets.
# This fixes the 403 ForbiddenByRbac errors in secrets.tf.
# ---------------------------------------------------------------------------
resource "azurerm_role_assignment" "terraform_keyvault_admin" {
  scope                = azurerm_key_vault.main.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}

output "backend_identity_id" {
  description = "Resource ID to attach to the backend app"
  value       = azurerm_user_assigned_identity.backend.id
}

output "backend_identity_client_id" {
  description = "Client ID the backend app uses to sign in"
  value       = azurerm_user_assigned_identity.backend.client_id
}

# Azure SQL secrets
# Wait for the "Secrets Officer" role to spread across Azure before creating
# secrets. Without this pause you get 403 ForbiddenByRbac.
resource "time_sleep" "wait_for_rbac" {
  depends_on      = [azurerm_role_assignment.terraform_keyvault_admin]
  create_duration = "120s"
}

# Azure SQL secrets

resource "azurerm_key_vault_secret" "sql_server" {
  name         = "SQL-SERVER"
  value        = "${var.sql_server_name}.database.windows.net"
  key_vault_id = azurerm_key_vault.main.id

  depends_on = [time_sleep.wait_for_rbac]
}

resource "azurerm_key_vault_secret" "sql_database" {
  name         = "SQL-DATABASE"
  value        = var.sql_database_name
  key_vault_id = azurerm_key_vault.main.id

  depends_on = [time_sleep.wait_for_rbac]
}

resource "azurerm_key_vault_secret" "sql_username" {
  name         = "SQL-USERNAME"
  value        = var.sql_username
  key_vault_id = azurerm_key_vault.main.id

  depends_on = [time_sleep.wait_for_rbac]
}

resource "azurerm_key_vault_secret" "sql_password" {
  name         = "SQL-PASSWORD"
  value        = var.sql_password
  key_vault_id = azurerm_key_vault.main.id

  depends_on = [time_sleep.wait_for_rbac]
}

resource "azurerm_key_vault_secret" "sql_connection_string" {
  name = "SQL-CONNECTION-STRING"

  value = "Server=tcp:${var.sql_server_name}.database.windows.net,1433;Initial Catalog=${var.sql_database_name};Persist Security Info=False;User ID=${var.sql_username};Password=${var.sql_password};MultipleActiveResultSets=False;Encrypt=True;TrustServerCertificate=False;Connection Timeout=30;"

  key_vault_id = azurerm_key_vault.main.id

  depends_on = [time_sleep.wait_for_rbac]
}

# Backend application secrets

resource "azurerm_key_vault_secret" "app_environment" {
  name         = "APP-ENVIRONMENT"
  value        = var.backend_environment
  key_vault_id = azurerm_key_vault.main.id

  depends_on = [time_sleep.wait_for_rbac]
}

resource "azurerm_key_vault_secret" "jwt_secret" {
  name         = "JWT-SECRET"
  value        = var.jwt_secret
  key_vault_id = azurerm_key_vault.main.id

  depends_on = [time_sleep.wait_for_rbac]
}

resource "azurerm_key_vault_secret" "api_key" {
  name         = "BACKEND-API-KEY"
  value        = var.api_key
  key_vault_id = azurerm_key_vault.main.id

  depends_on = [time_sleep.wait_for_rbac]
}

