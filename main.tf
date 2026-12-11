resource "random_id" "suffix" {
  byte_length = 4
}

resource "azurerm_resource_group" "lab" {
  name     = var.resource_group_name
  location = var.location

  tags = {
    environment = "dev"
    project     = "terraform-sec-ai"
  }
}

resource "azurerm_storage_account" "lab" {
  #checkov:skip=CKV_AZURE_33:Queue service logging not required for blob storage lab
  #checkov:skip=CKV_AZURE_59:Network rules managed via public_network_access_enabled = false
  #checkov:skip=CKV_AZURE_206:GRS replication used in lab; GZRS/RA-GRS not required
  #checkov:skip=CKV2_AZURE_1:Microsoft-managed encryption keys used in dev lab
  #checkov:skip=CKV2_AZURE_18:Microsoft-managed encryption keys used in dev lab
  #checkov:skip=CKV2_AZURE_33:Private endpoint omitted to avoid recurring VNet/NIC costs in lab
  #checkov:skip=CKV2_AZURE_38:Soft delete configured via blob_properties retention policy
  #checkov:skip=CKV2_AZURE_40:Shared key access required for lab validation
  #checkov:skip=CKV2_AZURE_41:SAS expiration policy configured in sas_policy block
  name                              = "bootcamp${random_id.suffix.hex}"
  resource_group_name               = azurerm_resource_group.lab.name
  location                          = azurerm_resource_group.lab.location
  account_tier                      = "Standard"
  account_replication_type          = "GRS"
  min_tls_version                   = "TLS1_2"
  https_traffic_only_enabled        = true
  public_network_access_enabled     = false
  allow_nested_items_to_be_public   = false
  shared_access_key_enabled         = true
  infrastructure_encryption_enabled = true
  cross_tenant_replication_enabled  = false

  blob_properties {
    delete_retention_policy {
      days = 7
    }
    container_delete_retention_policy {
      days = 7
    }
  }

  sas_policy {
    expiration_period = "01.00:00:00"
    expiration_action = "Log"
  }

  tags = {
    environment = "dev"
    project     = "terraform-sec-ai"
  }
}

# Fire PR security scan and AI bot
