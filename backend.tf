terraform {
  backend "azurerm" {
    resource_group_name  = "rg-tfstate-bootcamp"
    storage_account_name = "krish1313"
    container_name       = "tfstate"
    key                  = "day1.tfstate"
  }
}

