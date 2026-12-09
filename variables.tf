variable "location" {
  description = "Azure region for all resources."
  type        = string
  default     = "eastus"
}

variable "prefix" {
  description = "Short prefix for resource names — keep it lowercase, no spaces."
  type        = string
  default     = "bootcamp"
}

variable "environment" {
  description = "Environment label — dev, staging, or prod."
  type        = string
  default     = "dev"
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default = {
    Environment = "dev"
    ManagedBy   = "Terraform"
    Bootcamp    = "krish"
  }
}

