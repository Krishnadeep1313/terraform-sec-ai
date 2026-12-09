data "azurerm_client_config" "current" {}

resource "azurerm_cognitive_account" "openai" {
  #checkov:skip=CKV_AZURE_134:Managed network access used in dev sandbox
  #checkov:skip=CKV_AZURE_236:Local key auth intentionally enabled for Key Vault secret integration
  #checkov:skip=CKV_AZURE_247:Public endpoint required for GitHub Actions runner connectivity
  #checkov:skip=CKV2_AZURE_22:Microsoft-managed encryption keys used in dev sandbox
  name                          = "oai-bootcamp-${random_id.suffix.hex}"
  location                      = var.location
  resource_group_name           = azurerm_resource_group.lab.name
  kind                          = "OpenAI"
  sku_name                      = "S0"
  custom_subdomain_name         = "oai-bootcamp-${random_id.suffix.hex}"
  public_network_access_enabled = true
  local_auth_enabled            = true

  identity {
    type = "SystemAssigned"
  }

  tags = {
    environment = "dev"
    project     = "terraform-sec-ai"
  }
}

resource "azurerm_cognitive_deployment" "gpt4o" {
  name                 = "gpt-deployment"
  cognitive_account_id = azurerm_cognitive_account.openai.id

  model {
    format  = "OpenAI"
    name    = "gpt-4o"
    version = "2024-11-20"
  }

  scale {
    type     = "Standard"
    capacity = 10
  }
}

resource "azurerm_key_vault" "lab" {
  #checkov:skip=CKV_AZURE_189:Public network access allowed for Terraform OIDC runner secret writes
  #checkov:skip=CKV2_AZURE_32:Private endpoint omitted in dev sandbox
  name                        = "kv-bootcamp-${random_id.suffix.hex}"
  location                    = azurerm_resource_group.lab.location
  resource_group_name         = azurerm_resource_group.lab.name
  tenant_id                   = data.azurerm_client_config.current.tenant_id
  sku_name                    = "standard"
  enable_rbac_authorization   = true
  enabled_for_disk_encryption = true
  purge_protection_enabled    = true
  soft_delete_retention_days  = 7

  network_acls {
    default_action = "Deny"
    bypass         = "AzureServices"
  }

  tags = {
    environment = "dev"
    project     = "terraform-sec-ai"
  }
}

resource "azurerm_role_assignment" "kv_secrets_officer" {
  scope                = azurerm_key_vault.lab.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}

resource "azurerm_key_vault_secret" "openai_key" {
  name            = "openai-api-key"
  value           = azurerm_cognitive_account.openai.primary_access_key
  key_vault_id    = azurerm_key_vault.lab.id
  content_type    = "text/plain"
  expiration_date = "2027-12-31T23:59:59Z"

  depends_on = [azurerm_role_assignment.kv_secrets_officer]
}
