locals {
  # AzureRM provider expects lowercase sku names (standard|premium)
  key_vault_sku = "premium"
}

###############################################################
# Key Vaults - Dev
###############################################################
resource "azurerm_key_vault" "dev" {
  count                         = local.environment_enabled.dev ? 1 : 0
  name                          = local.environment_settings.dev.key_vault_name
  location                      = azurerm_resource_group.dev[count.index].location
  resource_group_name           = azurerm_resource_group.dev[count.index].name
  tenant_id                     = data.azurerm_client_config.current.tenant_id
  sku_name                      = local.key_vault_sku
  soft_delete_retention_days    = 90
  purge_protection_enabled      = true
  rbac_authorization_enabled    = true
  public_network_access_enabled = false

  network_acls {
    bypass         = "AzureServices"
    default_action = "Deny"
  }

  tags = local.env_tags.dev
}

resource "azurerm_private_endpoint" "dev_key_vault" {
  count               = local.environment_enabled.dev ? 1 : 0
  name                = "${local.prefix}-kv-pe-dev"
  location            = azurerm_resource_group.dev[count.index].location
  resource_group_name = azurerm_resource_group.dev[count.index].name
  subnet_id           = azurerm_subnet.dev_private_endpoints[count.index].id

  private_service_connection {
    name                           = "${local.prefix}-kv-psc-dev"
    private_connection_resource_id = azurerm_key_vault.dev[count.index].id
    is_manual_connection           = false
    subresource_names              = ["vault"]
  }

  private_dns_zone_group {
    name                 = "kv-dns"
    private_dns_zone_ids = [azurerm_private_dns_zone.dev["privatelink.vaultcore.azure.net"].id]
  }

  tags = local.env_tags.dev

  depends_on = [
    azurerm_private_dns_zone_virtual_network_link.dev["privatelink.vaultcore.azure.net"],
    azurerm_subnet_network_security_group_association.dev_private_endpoints
  ]
}

###############################################################
# Key Vaults - QA Primary
###############################################################
resource "azurerm_key_vault" "qa_primary" {
  count                         = local.environment_enabled.qa_primary ? 1 : 0
  name                          = local.environment_settings.qa_primary.key_vault_name
  location                      = azurerm_resource_group.qa_primary[count.index].location
  resource_group_name           = azurerm_resource_group.qa_primary[count.index].name
  tenant_id                     = data.azurerm_client_config.current.tenant_id
  sku_name                      = local.key_vault_sku
  soft_delete_retention_days    = 90
  purge_protection_enabled      = true
  rbac_authorization_enabled    = true
  public_network_access_enabled = false

  network_acls {
    bypass         = "AzureServices"
    default_action = "Deny"
  }

  tags = local.env_tags.qa_primary
}

resource "azurerm_private_endpoint" "qa_primary_key_vault" {
  count               = local.environment_enabled.qa_primary ? 1 : 0
  name                = "${local.prefix}-kv-pe-qa-primary"
  location            = azurerm_resource_group.qa_primary[count.index].location
  resource_group_name = azurerm_resource_group.qa_primary[count.index].name
  subnet_id           = azurerm_subnet.qa_primary_private_endpoints[count.index].id

  private_service_connection {
    name                           = "${local.prefix}-kv-psc-qa-primary"
    private_connection_resource_id = azurerm_key_vault.qa_primary[count.index].id
    is_manual_connection           = false
    subresource_names              = ["vault"]
  }

  private_dns_zone_group {
    name                 = "kv-dns"
    private_dns_zone_ids = [azurerm_private_dns_zone.qa_primary["privatelink.vaultcore.azure.net"].id]
  }

  tags = local.env_tags.qa_primary

  depends_on = [
    azurerm_private_dns_zone_virtual_network_link.qa_primary["privatelink.vaultcore.azure.net"],
    azurerm_subnet_network_security_group_association.qa_primary_private_endpoints
  ]
}

###############################################################
# Key Vaults - QA Secondary
###############################################################
resource "azurerm_key_vault" "qa_secondary" {
  count                         = local.environment_enabled.qa_secondary ? 1 : 0
  name                          = local.environment_settings.qa_secondary.key_vault_name
  location                      = azurerm_resource_group.qa_secondary[count.index].location
  resource_group_name           = azurerm_resource_group.qa_secondary[count.index].name
  tenant_id                     = data.azurerm_client_config.current.tenant_id
  sku_name                      = local.key_vault_sku
  soft_delete_retention_days    = 90
  purge_protection_enabled      = true
  rbac_authorization_enabled    = true
  public_network_access_enabled = false

  network_acls {
    bypass         = "AzureServices"
    default_action = "Deny"
  }

  tags = local.env_tags.qa_secondary
}

resource "azurerm_private_endpoint" "qa_secondary_key_vault" {
  count               = local.environment_enabled.qa_secondary ? 1 : 0
  name                = "${local.prefix}-kv-pe-qa-secondary"
  location            = azurerm_resource_group.qa_secondary[count.index].location
  resource_group_name = azurerm_resource_group.qa_secondary[count.index].name
  subnet_id           = azurerm_subnet.qa_secondary_private_endpoints[count.index].id

  private_service_connection {
    name                           = "${local.prefix}-kv-psc-qa-secondary"
    private_connection_resource_id = azurerm_key_vault.qa_secondary[count.index].id
    is_manual_connection           = false
    subresource_names              = ["vault"]
  }

  private_dns_zone_group {
    name                 = "kv-dns"
    private_dns_zone_ids = [azurerm_private_dns_zone.qa_secondary["privatelink.vaultcore.azure.net"].id]
  }

  tags = local.env_tags.qa_secondary

  depends_on = [
    azurerm_private_dns_zone_virtual_network_link.qa_secondary["privatelink.vaultcore.azure.net"],
    azurerm_subnet_network_security_group_association.qa_secondary_private_endpoints
  ]
}

###############################################################
# Key Vaults - Prod Primary
###############################################################
resource "azurerm_key_vault" "prod_primary" {
  count                         = local.environment_enabled.prod_primary ? 1 : 0
  name                          = local.environment_settings.prod_primary.key_vault_name
  location                      = azurerm_resource_group.prod_primary[count.index].location
  resource_group_name           = azurerm_resource_group.prod_primary[count.index].name
  tenant_id                     = data.azurerm_client_config.current.tenant_id
  sku_name                      = local.key_vault_sku
  soft_delete_retention_days    = 90
  purge_protection_enabled      = true
  rbac_authorization_enabled    = true
  public_network_access_enabled = false

  network_acls {
    bypass         = "AzureServices"
    default_action = "Deny"
  }

  tags = local.env_tags.prod_primary
}

resource "azurerm_private_endpoint" "prod_primary_key_vault" {
  count               = local.environment_enabled.prod_primary ? 1 : 0
  name                = "${local.prefix}-kv-pe-prod-primary"
  location            = azurerm_resource_group.prod_primary[count.index].location
  resource_group_name = azurerm_resource_group.prod_primary[count.index].name
  subnet_id           = azurerm_subnet.prod_primary_private_endpoints[count.index].id

  private_service_connection {
    name                           = "${local.prefix}-kv-psc-prod-primary"
    private_connection_resource_id = azurerm_key_vault.prod_primary[count.index].id
    is_manual_connection           = false
    subresource_names              = ["vault"]
  }

  private_dns_zone_group {
    name                 = "kv-dns"
    private_dns_zone_ids = [azurerm_private_dns_zone.prod_primary["privatelink.vaultcore.azure.net"].id]
  }

  tags = local.env_tags.prod_primary

  depends_on = [
    azurerm_private_dns_zone_virtual_network_link.prod_primary["privatelink.vaultcore.azure.net"],
    azurerm_subnet_network_security_group_association.prod_primary_private_endpoints
  ]
}

###############################################################
# Key Vaults - Prod Secondary
###############################################################
resource "azurerm_key_vault" "prod_secondary" {
  count                         = local.environment_enabled.prod_secondary ? 1 : 0
  name                          = local.environment_settings.prod_secondary.key_vault_name
  location                      = azurerm_resource_group.prod_secondary[count.index].location
  resource_group_name           = azurerm_resource_group.prod_secondary[count.index].name
  tenant_id                     = data.azurerm_client_config.current.tenant_id
  sku_name                      = local.key_vault_sku
  soft_delete_retention_days    = 90
  purge_protection_enabled      = true
  rbac_authorization_enabled    = true
  public_network_access_enabled = false

  network_acls {
    bypass         = "AzureServices"
    default_action = "Deny"
  }

  tags = local.env_tags.prod_secondary
}

resource "azurerm_private_endpoint" "prod_secondary_key_vault" {
  count               = local.environment_enabled.prod_secondary ? 1 : 0
  name                = "${local.prefix}-kv-pe-prod-secondary"
  location            = azurerm_resource_group.prod_secondary[count.index].location
  resource_group_name = azurerm_resource_group.prod_secondary[count.index].name
  subnet_id           = azurerm_subnet.prod_secondary_private_endpoints[count.index].id

  private_service_connection {
    name                           = "${local.prefix}-kv-psc-prod-secondary"
    private_connection_resource_id = azurerm_key_vault.prod_secondary[count.index].id
    is_manual_connection           = false
    subresource_names              = ["vault"]
  }

  private_dns_zone_group {
    name                 = "kv-dns"
    private_dns_zone_ids = [azurerm_private_dns_zone.prod_secondary["privatelink.vaultcore.azure.net"].id]
  }

  tags = local.env_tags.prod_secondary

  depends_on = [
    azurerm_private_dns_zone_virtual_network_link.prod_secondary["privatelink.vaultcore.azure.net"],
    azurerm_subnet_network_security_group_association.prod_secondary_private_endpoints
  ]
}
