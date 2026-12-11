terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~>5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~>3.0"
    }
  }
}

variable "subscription_id" {
  type = string
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

resource "random_string" "seed" {
  length  = 4
  special = false
  upper   = false
}


module "spacelift" {
  source = "../.."

  app_domain          = "spacelift.example.com"
  location            = "westeurope"
  resource_group_name = "self-hosted-v3-tf-testing-${random_string.seed.result}"
  postgres_version    = "18"
  db_sku_name         = "GP_Standard_D2ads_v5"

  k8s_default_node_pool = {
    vm_size = "Standard_B2as_v2"
  }
}
