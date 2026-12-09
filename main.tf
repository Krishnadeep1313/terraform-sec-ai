# Random suffix ensures the storage account name is globally unique
resource "random_id" "suffix" {
  byte_length = 4
}

# Resource Group
resource "azurerm_resource_group" "lab" {
  name     = "rg-${var.prefix}-${var.environment}"
  location = var.location
  tags     = var.tags
}

# ─────────────────────────────────────────────────────────────────────
# INTENTIONAL VULNERABILITY — used for Day 2 Checkov scanning exercise
# public_network_access_enabled = true is a deliberate security flaw.
# Students will see Checkov flag this, then the AI suggest a fix.
# ─────────────────────────────────────────────────────────────────────
resource "azurerm_storage_account" "lab" {
  name                     = "${var.prefix}${random_id.suffix.hex}"
  resource_group_name      = azurerm_resource_group.lab.name
  location                 = azurerm_resource_group.lab.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  min_tls_version          = "TLS1_2"

  # SECURITY FLAW: public access enabled — Checkov will flag this
  public_network_access_enabled = true

  tags = var.tags
}


# Triggering PR security scan and AI remediation

# Run PR Checkov + AI bot

# Trigger PR checks

# Fire PR security scan and AI bot
