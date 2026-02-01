locals {
  cmk_key_size = 3072
}

###############################################################
# Customer Managed Keys
###############################################################
resource "azurerm_key_vault_key" "dev" {
  count        = (local.environment_enabled.dev && local.cmk_required.dev) ? 1 : 0
  name         = "${local.prefix}-cmk-dev"
  key_vault_id = azurerm_key_vault.dev[count.index].id
  key_type     = "RSA"
  key_size     = local.cmk_key_size
  key_opts     = ["unwrapKey", "wrapKey"]

  depends_on = [
    azurerm_private_endpoint.dev_key_vault,
    azurerm_private_dns_zone_virtual_network_link.dev["privatelink.vaultcore.azure.net"]
  ]
}

resource "azurerm_key_vault_key" "qa_primary" {
  count        = local.environment_enabled.qa_primary ? 1 : 0
  name         = "${local.prefix}-cmk-qa-primary"
  key_vault_id = azurerm_key_vault.qa_primary[count.index].id
  key_type     = "RSA"
  key_size     = local.cmk_key_size
  key_opts     = ["unwrapKey", "wrapKey"]

  depends_on = [
    azurerm_private_endpoint.qa_primary_key_vault,
    azurerm_private_dns_zone_virtual_network_link.qa_primary["privatelink.vaultcore.azure.net"]
  ]
}

resource "azurerm_key_vault_key" "qa_secondary" {
  count        = local.environment_enabled.qa_secondary ? 1 : 0
  name         = "${local.prefix}-cmk-qa-secondary"
  key_vault_id = azurerm_key_vault.qa_secondary[count.index].id
  key_type     = "RSA"
  key_size     = local.cmk_key_size
  key_opts     = ["unwrapKey", "wrapKey"]

  depends_on = [
    azurerm_private_endpoint.qa_secondary_key_vault,
    azurerm_private_dns_zone_virtual_network_link.qa_secondary["privatelink.vaultcore.azure.net"]
  ]
}

resource "azurerm_key_vault_key" "prod_primary" {
  count        = local.environment_enabled.prod_primary ? 1 : 0
  name         = "${local.prefix}-cmk-prod-primary"
  key_vault_id = azurerm_key_vault.prod_primary[count.index].id
  key_type     = "RSA"
  key_size     = local.cmk_key_size
  key_opts     = ["unwrapKey", "wrapKey"]

  depends_on = [
    azurerm_private_endpoint.prod_primary_key_vault,
    azurerm_private_dns_zone_virtual_network_link.prod_primary["privatelink.vaultcore.azure.net"]
  ]
}

resource "azurerm_key_vault_key" "prod_secondary" {
  count        = local.environment_enabled.prod_secondary ? 1 : 0
  name         = "${local.prefix}-cmk-prod-secondary"
  key_vault_id = azurerm_key_vault.prod_secondary[count.index].id
  key_type     = "RSA"
  key_size     = local.cmk_key_size
  key_opts     = ["unwrapKey", "wrapKey"]

  depends_on = [
    azurerm_private_endpoint.prod_secondary_key_vault,
    azurerm_private_dns_zone_virtual_network_link.prod_secondary["privatelink.vaultcore.azure.net"]
  ]
}

###############################################################
# Role Assignments for CMKs
###############################################################
resource "azurerm_role_assignment" "dev_storage_cmk" {
  count                = (local.environment_enabled.dev && local.cmk_required.dev) ? 1 : 0
  scope                = azurerm_key_vault_key.dev[count.index].id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_user_assigned_identity.dev_storage[count.index].principal_id
}

resource "azurerm_role_assignment" "dev_openai_cmk" {
  count                = (local.environment_enabled.dev && local.cmk_required.dev) ? 1 : 0
  scope                = azurerm_key_vault_key.dev[count.index].id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_user_assigned_identity.dev_openai[count.index].principal_id
}

resource "azurerm_role_assignment" "qa_primary_storage_cmk" {
  count                = local.environment_enabled.qa_primary ? 1 : 0
  scope                = azurerm_key_vault_key.qa_primary[count.index].id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_user_assigned_identity.qa_primary_storage[count.index].principal_id
}

resource "azurerm_role_assignment" "qa_primary_openai_cmk" {
  count                = local.environment_enabled.qa_primary ? 1 : 0
  scope                = azurerm_key_vault_key.qa_primary[count.index].id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_user_assigned_identity.qa_primary_openai[count.index].principal_id
}

resource "azurerm_role_assignment" "qa_secondary_storage_cmk" {
  count                = local.environment_enabled.qa_secondary ? 1 : 0
  scope                = azurerm_key_vault_key.qa_secondary[count.index].id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_user_assigned_identity.qa_secondary_storage[count.index].principal_id
}

resource "azurerm_role_assignment" "qa_secondary_openai_cmk" {
  count                = local.environment_enabled.qa_secondary ? 1 : 0
  scope                = azurerm_key_vault_key.qa_secondary[count.index].id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_user_assigned_identity.qa_secondary_openai[count.index].principal_id
}

resource "azurerm_role_assignment" "prod_primary_storage_cmk" {
  count                = local.environment_enabled.prod_primary ? 1 : 0
  scope                = azurerm_key_vault_key.prod_primary[count.index].id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_user_assigned_identity.prod_primary_storage[count.index].principal_id
}

resource "azurerm_role_assignment" "prod_primary_openai_cmk" {
  count                = local.environment_enabled.prod_primary ? 1 : 0
  scope                = azurerm_key_vault_key.prod_primary[count.index].id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_user_assigned_identity.prod_primary_openai[count.index].principal_id
}

resource "azurerm_role_assignment" "prod_secondary_storage_cmk" {
  count                = local.environment_enabled.prod_secondary ? 1 : 0
  scope                = azurerm_key_vault_key.prod_secondary[count.index].id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_user_assigned_identity.prod_secondary_storage[count.index].principal_id
}

resource "azurerm_role_assignment" "prod_secondary_openai_cmk" {
  count                = local.environment_enabled.prod_secondary ? 1 : 0
  scope                = azurerm_key_vault_key.prod_secondary[count.index].id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_user_assigned_identity.prod_secondary_openai[count.index].principal_id
}
