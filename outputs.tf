output "resource_group_name" {
  value       = azurerm_resource_group.lab.name
  description = "Name of the resource group."
}

output "storage_account_name" {
  value       = azurerm_storage_account.lab.name
  description = "Storage account name — globally unique."
}

output "storage_account_id" {
  value       = azurerm_storage_account.lab.id
  description = "Storage account resource ID."
}


output "openai_endpoint" {
  description = "Azure OpenAI endpoint URL"
  value       = azurerm_cognitive_account.openai.endpoint
}

output "openai_deployment_name" {
  description = "Azure OpenAI model deployment name"
  value       = azurerm_cognitive_deployment.gpt4o.name
}

output "key_vault_name" {
  description = "Azure Key Vault storing the OpenAI API key"
  value       = azurerm_key_vault.lab.name
}
