locals {
  storage_account_kind = "StorageV2"
}

###############################################################
# Storage Accounts - Dev (azapi to avoid shared key reads)
###############################################################
resource "azapi_resource" "dev_storage" {
  count = local.environment_enabled.dev ? 1 : 0

  type      = "Microsoft.Storage/storageAccounts@2023-05-01"
  name      = local.environment_settings.dev.storage_account_name
  location  = azurerm_resource_group.dev[count.index].location
  parent_id = azurerm_resource_group.dev[count.index].id

  identity {
    type = "UserAssigned"
    identity_ids = [
      azurerm_user_assigned_identity.dev_storage[count.index].id
    ]
  }

  body = {
    sku = {
      name = "Standard_ZRS"
    }
    kind       = local.storage_account_kind
    properties = {
      allowBlobPublicAccess        = false
      allowSharedKeyAccess         = false
      defaultToOAuthAuthentication = true
      minimumTlsVersion            = "TLS1_2"
      supportsHttpsTrafficOnly     = true
      encryption = {
        keySource                       = "Microsoft.Storage"
        requireInfrastructureEncryption = true
      }
      networkAcls = {
        bypass        = "AzureServices"
        defaultAction = "Deny"
        virtualNetworkRules = [
          {
            id     = azurerm_subnet.dev_private_endpoints[count.index].id
            action = "Allow"
          }
        ]
      }
    }
    tags = local.env_tags.dev
  }

  response_export_values = ["id"]
}

resource "azurerm_private_endpoint" "dev_storage_blob" {
  count               = local.environment_enabled.dev ? 1 : 0
  name                = "${local.prefix}-st-pe-dev"
  location            = azurerm_resource_group.dev[count.index].location
  resource_group_name = azurerm_resource_group.dev[count.index].name
  subnet_id           = azurerm_subnet.dev_private_endpoints[count.index].id

  private_service_connection {
    name                           = "${local.prefix}-st-psc-dev"
    private_connection_resource_id = azapi_resource.dev_storage[count.index].id
    subresource_names              = ["blob"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name = "storage-blob"
    private_dns_zone_ids = [
      azurerm_private_dns_zone.dev["privatelink.blob.core.windows.net"].id
    ]
  }

  tags = local.env_tags.dev

  depends_on = [
    azurerm_private_dns_zone_virtual_network_link.dev["privatelink.blob.core.windows.net"],
    azurerm_subnet_network_security_group_association.dev_private_endpoints
  ]
}

###############################################################
# Storage Accounts - QA Primary
###############################################################
resource "azurerm_storage_account" "qa_primary" {
  count                             = local.environment_enabled.qa_primary ? 1 : 0
  name                              = local.environment_settings.qa_primary.storage_account_name
  resource_group_name               = azurerm_resource_group.qa_primary[count.index].name
  location                          = azurerm_resource_group.qa_primary[count.index].location
  account_kind                      = local.storage_account_kind
  account_tier                      = "Standard"
  account_replication_type          = "ZRS"
  min_tls_version                   = "TLS1_2"
  allow_nested_items_to_be_public   = false
  infrastructure_encryption_enabled = true
  public_network_access_enabled     = false
  shared_access_key_enabled         = false
  default_to_oauth_authentication   = true

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.qa_primary_storage[count.index].id]
  }

  customer_managed_key {
    key_vault_key_id          = azurerm_key_vault_key.qa_primary[count.index].id
    user_assigned_identity_id = azurerm_user_assigned_identity.qa_primary_storage[count.index].id
  }

  network_rules {
    default_action             = "Deny"
    bypass                     = ["AzureServices"]
    virtual_network_subnet_ids = [azurerm_subnet.qa_primary_private_endpoints[count.index].id]
  }

  tags = local.env_tags.qa_primary

  depends_on = [azurerm_role_assignment.qa_primary_storage_cmk]
}

resource "azurerm_private_endpoint" "qa_primary_storage_blob" {
  count               = local.environment_enabled.qa_primary ? 1 : 0
  name                = "${local.prefix}-st-pe-qa-primary"
  location            = azurerm_resource_group.qa_primary[count.index].location
  resource_group_name = azurerm_resource_group.qa_primary[count.index].name
  subnet_id           = azurerm_subnet.qa_primary_private_endpoints[count.index].id

  private_service_connection {
    name                           = "${local.prefix}-st-psc-qa-primary"
    private_connection_resource_id = azurerm_storage_account.qa_primary[count.index].id
    subresource_names              = ["blob"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name = "storage-blob"
    private_dns_zone_ids = [
      azurerm_private_dns_zone.qa_primary["privatelink.blob.core.windows.net"].id
    ]
  }

  tags = local.env_tags.qa_primary

  depends_on = [
    azurerm_private_dns_zone_virtual_network_link.qa_primary["privatelink.blob.core.windows.net"],
    azurerm_subnet_network_security_group_association.qa_primary_private_endpoints
  ]
}

###############################################################
# Storage Accounts - QA Secondary
###############################################################
resource "azurerm_storage_account" "qa_secondary" {
  count                             = local.environment_enabled.qa_secondary ? 1 : 0
  name                              = local.environment_settings.qa_secondary.storage_account_name
  resource_group_name               = azurerm_resource_group.qa_secondary[count.index].name
  location                          = azurerm_resource_group.qa_secondary[count.index].location
  account_kind                      = local.storage_account_kind
  account_tier                      = "Standard"
  account_replication_type          = "ZRS"
  min_tls_version                   = "TLS1_2"
  allow_nested_items_to_be_public   = false
  infrastructure_encryption_enabled = true
  public_network_access_enabled     = false
  shared_access_key_enabled         = false
  default_to_oauth_authentication   = true

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.qa_secondary_storage[count.index].id]
  }

  customer_managed_key {
    key_vault_key_id          = azurerm_key_vault_key.qa_secondary[count.index].id
    user_assigned_identity_id = azurerm_user_assigned_identity.qa_secondary_storage[count.index].id
  }

  network_rules {
    default_action             = "Deny"
    bypass                     = ["AzureServices"]
    virtual_network_subnet_ids = [azurerm_subnet.qa_secondary_private_endpoints[count.index].id]
  }

  tags = local.env_tags.qa_secondary

  depends_on = [azurerm_role_assignment.qa_secondary_storage_cmk]
}

resource "azurerm_private_endpoint" "qa_secondary_storage_blob" {
  count               = local.environment_enabled.qa_secondary ? 1 : 0
  name                = "${local.prefix}-st-pe-qa-secondary"
  location            = azurerm_resource_group.qa_secondary[count.index].location
  resource_group_name = azurerm_resource_group.qa_secondary[count.index].name
  subnet_id           = azurerm_subnet.qa_secondary_private_endpoints[count.index].id

  private_service_connection {
    name                           = "${local.prefix}-st-psc-qa-secondary"
    private_connection_resource_id = azurerm_storage_account.qa_secondary[count.index].id
    subresource_names              = ["blob"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name = "storage-blob"
    private_dns_zone_ids = [
      azurerm_private_dns_zone.qa_secondary["privatelink.blob.core.windows.net"].id
    ]
  }

  tags = local.env_tags.qa_secondary

  depends_on = [
    azurerm_private_dns_zone_virtual_network_link.qa_secondary["privatelink.blob.core.windows.net"],
    azurerm_subnet_network_security_group_association.qa_secondary_private_endpoints
  ]
}

###############################################################
# Storage Accounts - Prod Primary
###############################################################
resource "azurerm_storage_account" "prod_primary" {
  count                             = local.environment_enabled.prod_primary ? 1 : 0
  name                              = local.environment_settings.prod_primary.storage_account_name
  resource_group_name               = azurerm_resource_group.prod_primary[count.index].name
  location                          = azurerm_resource_group.prod_primary[count.index].location
  account_kind                      = local.storage_account_kind
  account_tier                      = "Standard"
  account_replication_type          = "ZRS"
  min_tls_version                   = "TLS1_2"
  allow_nested_items_to_be_public   = false
  infrastructure_encryption_enabled = true
  public_network_access_enabled     = false

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.prod_primary_storage[count.index].id]
  }

  customer_managed_key {
    key_vault_key_id          = azurerm_key_vault_key.prod_primary[count.index].id
    user_assigned_identity_id = azurerm_user_assigned_identity.prod_primary_storage[count.index].id
  }

  network_rules {
    default_action             = "Deny"
    bypass                     = ["AzureServices"]
    virtual_network_subnet_ids = [azurerm_subnet.prod_primary_private_endpoints[count.index].id]
  }

  tags = local.env_tags.prod_primary

  depends_on = [azurerm_role_assignment.prod_primary_storage_cmk]
}

resource "azurerm_private_endpoint" "prod_primary_storage_blob" {
  count               = local.environment_enabled.prod_primary ? 1 : 0
  name                = "${local.prefix}-st-pe-prod-primary"
  location            = azurerm_resource_group.prod_primary[count.index].location
  resource_group_name = azurerm_resource_group.prod_primary[count.index].name
  subnet_id           = azurerm_subnet.prod_primary_private_endpoints[count.index].id

  private_service_connection {
    name                           = "${local.prefix}-st-psc-prod-primary"
    private_connection_resource_id = azurerm_storage_account.prod_primary[count.index].id
    subresource_names              = ["blob"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name = "storage-blob"
    private_dns_zone_ids = [
      azurerm_private_dns_zone.prod_primary["privatelink.blob.core.windows.net"].id
    ]
  }

  tags = local.env_tags.prod_primary

  depends_on = [
    azurerm_private_dns_zone_virtual_network_link.prod_primary["privatelink.blob.core.windows.net"],
    azurerm_subnet_network_security_group_association.prod_primary_private_endpoints
  ]
}

###############################################################
# Storage Accounts - Prod Secondary
###############################################################
resource "azurerm_storage_account" "prod_secondary" {
  count                             = local.environment_enabled.prod_secondary ? 1 : 0
  name                              = local.environment_settings.prod_secondary.storage_account_name
  resource_group_name               = azurerm_resource_group.prod_secondary[count.index].name
  location                          = azurerm_resource_group.prod_secondary[count.index].location
  account_kind                      = local.storage_account_kind
  account_tier                      = "Standard"
  account_replication_type          = "ZRS"
  min_tls_version                   = "TLS1_2"
  allow_nested_items_to_be_public   = false
  infrastructure_encryption_enabled = true
  public_network_access_enabled     = false

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.prod_secondary_storage[count.index].id]
  }

  customer_managed_key {
    key_vault_key_id          = azurerm_key_vault_key.prod_secondary[count.index].id
    user_assigned_identity_id = azurerm_user_assigned_identity.prod_secondary_storage[count.index].id
  }

  network_rules {
    default_action             = "Deny"
    bypass                     = ["AzureServices"]
    virtual_network_subnet_ids = [azurerm_subnet.prod_secondary_private_endpoints[count.index].id]
  }

  tags = local.env_tags.prod_secondary

  depends_on = [azurerm_role_assignment.prod_secondary_storage_cmk]
}

resource "azurerm_private_endpoint" "prod_secondary_storage_blob" {
  count               = local.environment_enabled.prod_secondary ? 1 : 0
  name                = "${local.prefix}-st-pe-prod-secondary"
  location            = azurerm_resource_group.prod_secondary[count.index].location
  resource_group_name = azurerm_resource_group.prod_secondary[count.index].name
  subnet_id           = azurerm_subnet.prod_secondary_private_endpoints[count.index].id

  private_service_connection {
    name                           = "${local.prefix}-st-psc-prod-secondary"
    private_connection_resource_id = azurerm_storage_account.prod_secondary[count.index].id
    subresource_names              = ["blob"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name = "storage-blob"
    private_dns_zone_ids = [
      azurerm_private_dns_zone.prod_secondary["privatelink.blob.core.windows.net"].id
    ]
  }

  tags = local.env_tags.prod_secondary

  depends_on = [
    azurerm_private_dns_zone_virtual_network_link.prod_secondary["privatelink.blob.core.windows.net"],
    azurerm_subnet_network_security_group_association.prod_secondary_private_endpoints
  ]
}
