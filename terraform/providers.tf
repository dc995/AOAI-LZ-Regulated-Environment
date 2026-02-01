provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }

    key_vault {
      purge_soft_delete_on_destroy    = false
      recover_soft_deleted_key_vaults = true
    }
  }

  use_msi = var.use_managed_identity
}

provider "azapi" {
  use_msi = var.use_managed_identity
}

data "azurerm_client_config" "current" {}
