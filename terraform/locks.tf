locals {
  # Mapping ensures we only toggle locks via a single boolean.
  apply_resource_locks = var.enable_resource_locks
}

###############################################################
# Resource Locks - Dev
###############################################################
resource "azurerm_management_lock" "dev_key_vault" {
  count      = (local.apply_resource_locks && local.environment_enabled.dev) ? 1 : 0
  name       = "${local.prefix}-lock-kv-dev"
  scope      = azurerm_key_vault.dev[count.index].id
  lock_level = "CanNotDelete"
  notes      = "Protects the dev Key Vault from accidental deletion."

  depends_on = [
    azurerm_monitor_diagnostic_setting.dev_key_vault,
    azurerm_private_endpoint.dev_key_vault
  ]
}

resource "azurerm_management_lock" "dev_storage" {
  count      = (local.apply_resource_locks && local.environment_enabled.dev) ? 1 : 0
  name       = "${local.prefix}-lock-st-dev"
  scope      = azapi_resource.dev_storage[count.index].id
  lock_level = "CanNotDelete"
  notes      = "Protects the dev diagnostics storage account."

  depends_on = [
    azurerm_monitor_diagnostic_setting.dev_storage,
    azurerm_private_endpoint.dev_storage_blob
  ]
}

resource "azurerm_management_lock" "dev_vnet" {
  count      = (local.apply_resource_locks && local.environment_enabled.dev) ? 1 : 0
  name       = "${local.prefix}-lock-vnet-dev"
  scope      = azurerm_virtual_network.dev[count.index].id
  lock_level = "CanNotDelete"
  notes      = "Protects the dev virtual network from deletion."

  depends_on = [
    azurerm_virtual_network.dev
  ]
}

###############################################################
# Resource Locks - QA Primary
###############################################################
resource "azurerm_management_lock" "qa_primary_key_vault" {
  count      = (local.apply_resource_locks && local.environment_enabled.qa_primary) ? 1 : 0
  name       = "${local.prefix}-lock-kv-qa-primary"
  scope      = azurerm_key_vault.qa_primary[count.index].id
  lock_level = "CanNotDelete"
  notes      = "Protects the QA primary Key Vault from accidental deletion."

  depends_on = [
    azurerm_monitor_diagnostic_setting.qa_primary_key_vault,
    azurerm_private_endpoint.qa_primary_key_vault
  ]
}

resource "azurerm_management_lock" "qa_primary_storage" {
  count      = (local.apply_resource_locks && local.environment_enabled.qa_primary) ? 1 : 0
  name       = "${local.prefix}-lock-st-qa-primary"
  scope      = azurerm_storage_account.qa_primary[count.index].id
  lock_level = "CanNotDelete"
  notes      = "Protects the QA primary diagnostics storage account."

  depends_on = [
    azurerm_monitor_diagnostic_setting.qa_primary_storage,
    azurerm_private_endpoint.qa_primary_storage_blob
  ]
}

resource "azurerm_management_lock" "qa_primary_vnet" {
  count      = (local.apply_resource_locks && local.environment_enabled.qa_primary) ? 1 : 0
  name       = "${local.prefix}-lock-vnet-qa-primary"
  scope      = azurerm_virtual_network.qa_primary[count.index].id
  lock_level = "CanNotDelete"
  notes      = "Protects the QA primary virtual network from deletion."

  depends_on = [
    azurerm_virtual_network.qa_primary
  ]
}

###############################################################
# Resource Locks - QA Secondary
###############################################################
resource "azurerm_management_lock" "qa_secondary_key_vault" {
  count      = (local.apply_resource_locks && local.environment_enabled.qa_secondary) ? 1 : 0
  name       = "${local.prefix}-lock-kv-qa-secondary"
  scope      = azurerm_key_vault.qa_secondary[count.index].id
  lock_level = "CanNotDelete"
  notes      = "Protects the QA secondary Key Vault from accidental deletion."

  depends_on = [
    azurerm_monitor_diagnostic_setting.qa_secondary_key_vault,
    azurerm_private_endpoint.qa_secondary_key_vault
  ]
}

resource "azurerm_management_lock" "qa_secondary_storage" {
  count      = (local.apply_resource_locks && local.environment_enabled.qa_secondary) ? 1 : 0
  name       = "${local.prefix}-lock-st-qa-secondary"
  scope      = azurerm_storage_account.qa_secondary[count.index].id
  lock_level = "CanNotDelete"
  notes      = "Protects the QA secondary diagnostics storage account."

  depends_on = [
    azurerm_monitor_diagnostic_setting.qa_secondary_storage,
    azurerm_private_endpoint.qa_secondary_storage_blob
  ]
}

resource "azurerm_management_lock" "qa_secondary_vnet" {
  count      = (local.apply_resource_locks && local.environment_enabled.qa_secondary) ? 1 : 0
  name       = "${local.prefix}-lock-vnet-qa-secondary"
  scope      = azurerm_virtual_network.qa_secondary[count.index].id
  lock_level = "CanNotDelete"
  notes      = "Protects the QA secondary virtual network from deletion."

  depends_on = [
    azurerm_virtual_network.qa_secondary
  ]
}

###############################################################
# Resource Locks - Prod Primary
###############################################################
resource "azurerm_management_lock" "prod_primary_key_vault" {
  count      = (local.apply_resource_locks && local.environment_enabled.prod_primary) ? 1 : 0
  name       = "${local.prefix}-lock-kv-prod-primary"
  scope      = azurerm_key_vault.prod_primary[count.index].id
  lock_level = "CanNotDelete"
  notes      = "Protects the prod primary Key Vault from accidental deletion."

  depends_on = [
    azurerm_monitor_diagnostic_setting.prod_primary_key_vault,
    azurerm_private_endpoint.prod_primary_key_vault
  ]
}

resource "azurerm_management_lock" "prod_primary_storage" {
  count      = (local.apply_resource_locks && local.environment_enabled.prod_primary) ? 1 : 0
  name       = "${local.prefix}-lock-st-prod-primary"
  scope      = azurerm_storage_account.prod_primary[count.index].id
  lock_level = "CanNotDelete"
  notes      = "Protects the prod primary diagnostics storage account."

  depends_on = [
    azurerm_monitor_diagnostic_setting.prod_primary_storage,
    azurerm_private_endpoint.prod_primary_storage_blob
  ]
}

resource "azurerm_management_lock" "prod_primary_vnet" {
  count      = (local.apply_resource_locks && local.environment_enabled.prod_primary) ? 1 : 0
  name       = "${local.prefix}-lock-vnet-prod-primary"
  scope      = azurerm_virtual_network.prod_primary[count.index].id
  lock_level = "CanNotDelete"
  notes      = "Protects the prod primary virtual network from deletion."

  depends_on = [
    azurerm_virtual_network.prod_primary
  ]
}

###############################################################
# Resource Locks - Prod Secondary
###############################################################
resource "azurerm_management_lock" "prod_secondary_key_vault" {
  count      = (local.apply_resource_locks && local.environment_enabled.prod_secondary) ? 1 : 0
  name       = "${local.prefix}-lock-kv-prod-secondary"
  scope      = azurerm_key_vault.prod_secondary[count.index].id
  lock_level = "CanNotDelete"
  notes      = "Protects the prod secondary Key Vault from accidental deletion."

  depends_on = [
    azurerm_monitor_diagnostic_setting.prod_secondary_key_vault,
    azurerm_private_endpoint.prod_secondary_key_vault
  ]
}

resource "azurerm_management_lock" "prod_secondary_storage" {
  count      = (local.apply_resource_locks && local.environment_enabled.prod_secondary) ? 1 : 0
  name       = "${local.prefix}-lock-st-prod-secondary"
  scope      = azurerm_storage_account.prod_secondary[count.index].id
  lock_level = "CanNotDelete"
  notes      = "Protects the prod secondary diagnostics storage account."

  depends_on = [
    azurerm_monitor_diagnostic_setting.prod_secondary_storage,
    azurerm_private_endpoint.prod_secondary_storage_blob
  ]
}

resource "azurerm_management_lock" "prod_secondary_vnet" {
  count      = (local.apply_resource_locks && local.environment_enabled.prod_secondary) ? 1 : 0
  name       = "${local.prefix}-lock-vnet-prod-secondary"
  scope      = azurerm_virtual_network.prod_secondary[count.index].id
  lock_level = "CanNotDelete"
  notes      = "Protects the prod secondary virtual network from deletion."

  depends_on = [
    azurerm_virtual_network.prod_secondary
  ]
}
