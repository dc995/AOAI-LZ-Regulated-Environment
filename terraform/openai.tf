locals {
  cognitive_private_dns_zones = [
    "privatelink.openai.azure.com",
    "privatelink.cognitiveservices.azure.com"
  ]
}

###############################################################
# Azure OpenAI - Dev
###############################################################
resource "azurerm_cognitive_account" "dev" {
  count                        = local.environment_enabled.dev ? 1 : 0
  name                          = local.environment_settings.dev.openai_account_name
  location                      = azurerm_resource_group.dev[count.index].location
  resource_group_name           = azurerm_resource_group.dev[count.index].name
  kind                          = "OpenAI"
  sku_name                      = var.openai_sku_name
  public_network_access_enabled = false
  custom_subdomain_name         = "${local.prefix}-${local.environment_settings.dev.environment}-${local.environment_settings.dev.role}"

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.dev_openai[count.index].id]
  }

  dynamic "customer_managed_key" {
    for_each = local.cmk_required.dev ? [1] : []
    content {
      key_vault_key_id   = azurerm_key_vault_key.dev[0].id
      identity_client_id = azurerm_user_assigned_identity.dev_openai[count.index].client_id
    }
  }

  tags = local.env_tags.dev

  depends_on = [
    azurerm_private_endpoint.dev_key_vault
  ]
}

resource "azurerm_private_endpoint" "dev_openai" {
  count               = local.environment_enabled.dev ? 1 : 0
  name                = "${local.prefix}-openai-pe-dev"
  location            = azurerm_resource_group.dev[count.index].location
  resource_group_name = azurerm_resource_group.dev[count.index].name
  subnet_id           = azurerm_subnet.dev_private_endpoints[count.index].id

  private_service_connection {
    name                           = "${local.prefix}-openai-psc-dev"
    private_connection_resource_id = azurerm_cognitive_account.dev[count.index].id
    subresource_names              = ["account"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name = "openai-dns"
    private_dns_zone_ids = [
      azurerm_private_dns_zone.dev["privatelink.openai.azure.com"].id,
      azurerm_private_dns_zone.dev["privatelink.cognitiveservices.azure.com"].id
    ]
  }

  tags = local.env_tags.dev

  depends_on = [
    azurerm_private_dns_zone_virtual_network_link.dev["privatelink.openai.azure.com"],
    azurerm_private_dns_zone_virtual_network_link.dev["privatelink.cognitiveservices.azure.com"],
    azurerm_subnet_network_security_group_association.dev_private_endpoints
  ]
}

resource "azurerm_cognitive_deployment" "dev" {
  for_each             = local.environment_enabled.dev ? { for model in var.allowed_models.dev : model => model } : {}
  name                 = "${each.value}-${local.environment_settings.dev.environment}"
  cognitive_account_id = azurerm_cognitive_account.dev[0].id

  model {
    format  = "OpenAI"
    name    = each.value
    version = lookup(var.model_versions, each.value, "latest")
  }

  sku {
    name     = "Standard"
    capacity = 1
  }
}

###############################################################
# Azure OpenAI - QA Primary
###############################################################
resource "azurerm_cognitive_account" "qa_primary" {
  count                        = local.environment_enabled.qa_primary ? 1 : 0
  name                          = local.environment_settings.qa_primary.openai_account_name
  location                      = azurerm_resource_group.qa_primary[count.index].location
  resource_group_name           = azurerm_resource_group.qa_primary[count.index].name
  kind                          = "OpenAI"
  sku_name                      = var.openai_sku_name
  public_network_access_enabled = false
  custom_subdomain_name         = "${local.prefix}-${local.environment_settings.qa_primary.environment}-${local.environment_settings.qa_primary.role}"

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.qa_primary_openai[count.index].id]
  }

  customer_managed_key {
    key_vault_key_id   = azurerm_key_vault_key.qa_primary[count.index].id
    identity_client_id = azurerm_user_assigned_identity.qa_primary_openai[count.index].client_id
  }

  tags = local.env_tags.qa_primary

  depends_on = [
    azurerm_role_assignment.qa_primary_openai_cmk,
    azurerm_private_endpoint.qa_primary_key_vault
  ]
}

resource "azurerm_private_endpoint" "qa_primary_openai" {
  count               = local.environment_enabled.qa_primary ? 1 : 0
  name                = "${local.prefix}-openai-pe-qa-primary"
  location            = azurerm_resource_group.qa_primary[count.index].location
  resource_group_name = azurerm_resource_group.qa_primary[count.index].name
  subnet_id           = azurerm_subnet.qa_primary_private_endpoints[count.index].id

  private_service_connection {
    name                           = "${local.prefix}-openai-psc-qa-primary"
    private_connection_resource_id = azurerm_cognitive_account.qa_primary[count.index].id
    subresource_names              = ["account"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name = "openai-dns"
    private_dns_zone_ids = [
      azurerm_private_dns_zone.qa_primary["privatelink.openai.azure.com"].id,
      azurerm_private_dns_zone.qa_primary["privatelink.cognitiveservices.azure.com"].id
    ]
  }

  tags = local.env_tags.qa_primary

  depends_on = [
    azurerm_private_dns_zone_virtual_network_link.qa_primary["privatelink.openai.azure.com"],
    azurerm_private_dns_zone_virtual_network_link.qa_primary["privatelink.cognitiveservices.azure.com"],
    azurerm_subnet_network_security_group_association.qa_primary_private_endpoints
  ]
}

resource "azurerm_cognitive_deployment" "qa_primary" {
  for_each             = local.environment_enabled.qa_primary ? { for model in var.allowed_models.qa_primary : model => model } : {}
  name                 = "${each.value}-qa-primary"
  cognitive_account_id = azurerm_cognitive_account.qa_primary[0].id

  model {
    format  = "OpenAI"
    name    = each.value
    version = lookup(var.model_versions, each.value, "latest")
  }

  sku {
    name     = "Standard"
    capacity = 1
  }
}

###############################################################
# Azure OpenAI - QA Secondary
###############################################################
resource "azurerm_cognitive_account" "qa_secondary" {
  count                        = local.environment_enabled.qa_secondary ? 1 : 0
  name                          = local.environment_settings.qa_secondary.openai_account_name
  location                      = azurerm_resource_group.qa_secondary[count.index].location
  resource_group_name           = azurerm_resource_group.qa_secondary[count.index].name
  kind                          = "OpenAI"
  sku_name                      = var.openai_sku_name
  public_network_access_enabled = false
  custom_subdomain_name         = "${local.prefix}-${local.environment_settings.qa_secondary.environment}-${local.environment_settings.qa_secondary.role}"

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.qa_secondary_openai[count.index].id]
  }

  customer_managed_key {
    key_vault_key_id   = azurerm_key_vault_key.qa_secondary[count.index].id
    identity_client_id = azurerm_user_assigned_identity.qa_secondary_openai[count.index].client_id
  }

  tags = local.env_tags.qa_secondary

  depends_on = [
    azurerm_role_assignment.qa_secondary_openai_cmk,
    azurerm_private_endpoint.qa_secondary_key_vault
  ]
}

resource "azurerm_private_endpoint" "qa_secondary_openai" {
  count               = local.environment_enabled.qa_secondary ? 1 : 0
  name                = "${local.prefix}-openai-pe-qa-secondary"
  location            = azurerm_resource_group.qa_secondary[count.index].location
  resource_group_name = azurerm_resource_group.qa_secondary[count.index].name
  subnet_id           = azurerm_subnet.qa_secondary_private_endpoints[count.index].id

  private_service_connection {
    name                           = "${local.prefix}-openai-psc-qa-secondary"
    private_connection_resource_id = azurerm_cognitive_account.qa_secondary[count.index].id
    subresource_names              = ["account"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name = "openai-dns"
    private_dns_zone_ids = [
      azurerm_private_dns_zone.qa_secondary["privatelink.openai.azure.com"].id,
      azurerm_private_dns_zone.qa_secondary["privatelink.cognitiveservices.azure.com"].id
    ]
  }

  tags = local.env_tags.qa_secondary

  depends_on = [
    azurerm_private_dns_zone_virtual_network_link.qa_secondary["privatelink.openai.azure.com"],
    azurerm_private_dns_zone_virtual_network_link.qa_secondary["privatelink.cognitiveservices.azure.com"],
    azurerm_subnet_network_security_group_association.qa_secondary_private_endpoints
  ]
}

resource "azurerm_cognitive_deployment" "qa_secondary" {
  for_each             = local.environment_enabled.qa_secondary ? { for model in var.allowed_models.qa_secondary : model => model } : {}
  name                 = "${each.value}-qa-secondary"
  cognitive_account_id = azurerm_cognitive_account.qa_secondary[0].id

  model {
    format  = "OpenAI"
    name    = each.value
    version = lookup(var.model_versions, each.value, "latest")
  }

  sku {
    name     = "Standard"
    capacity = 1
  }
}

###############################################################
# Azure OpenAI - Prod Primary
###############################################################
resource "azurerm_cognitive_account" "prod_primary" {
  count                        = local.environment_enabled.prod_primary ? 1 : 0
  name                          = local.environment_settings.prod_primary.openai_account_name
  location                      = azurerm_resource_group.prod_primary[count.index].location
  resource_group_name           = azurerm_resource_group.prod_primary[count.index].name
  kind                          = "OpenAI"
  sku_name                      = var.openai_sku_name
  public_network_access_enabled = false
  custom_subdomain_name         = "${local.prefix}-${local.environment_settings.prod_primary.environment}-${local.environment_settings.prod_primary.role}"

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.prod_primary_openai[count.index].id]
  }

  customer_managed_key {
    key_vault_key_id   = azurerm_key_vault_key.prod_primary[count.index].id
    identity_client_id = azurerm_user_assigned_identity.prod_primary_openai[count.index].client_id
  }

  tags = local.env_tags.prod_primary

  depends_on = [
    azurerm_role_assignment.prod_primary_openai_cmk,
    azurerm_private_endpoint.prod_primary_key_vault
  ]
}

resource "azurerm_private_endpoint" "prod_primary_openai" {
  count               = local.environment_enabled.prod_primary ? 1 : 0
  name                = "${local.prefix}-openai-pe-prod-primary"
  location            = azurerm_resource_group.prod_primary[count.index].location
  resource_group_name = azurerm_resource_group.prod_primary[count.index].name
  subnet_id           = azurerm_subnet.prod_primary_private_endpoints[count.index].id

  private_service_connection {
    name                           = "${local.prefix}-openai-psc-prod-primary"
    private_connection_resource_id = azurerm_cognitive_account.prod_primary[count.index].id
    subresource_names              = ["account"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name = "openai-dns"
    private_dns_zone_ids = [
      azurerm_private_dns_zone.prod_primary["privatelink.openai.azure.com"].id,
      azurerm_private_dns_zone.prod_primary["privatelink.cognitiveservices.azure.com"].id
    ]
  }

  tags = local.env_tags.prod_primary

  depends_on = [
    azurerm_private_dns_zone_virtual_network_link.prod_primary["privatelink.openai.azure.com"],
    azurerm_private_dns_zone_virtual_network_link.prod_primary["privatelink.cognitiveservices.azure.com"],
    azurerm_subnet_network_security_group_association.prod_primary_private_endpoints
  ]
}

resource "azurerm_cognitive_deployment" "prod_primary" {
  for_each             = local.environment_enabled.prod_primary ? { for model in var.allowed_models.prod_primary : model => model } : {}
  name                 = "${each.value}-prod-primary"
  cognitive_account_id = azurerm_cognitive_account.prod_primary[0].id

  model {
    format  = "OpenAI"
    name    = each.value
    version = lookup(var.model_versions, each.value, "latest")
  }

  sku {
    name     = "Standard"
    capacity = 1
  }
}

###############################################################
# Azure OpenAI - Prod Secondary
###############################################################
resource "azurerm_cognitive_account" "prod_secondary" {
  count                        = local.environment_enabled.prod_secondary ? 1 : 0
  name                          = local.environment_settings.prod_secondary.openai_account_name
  location                      = azurerm_resource_group.prod_secondary[count.index].location
  resource_group_name           = azurerm_resource_group.prod_secondary[count.index].name
  kind                          = "OpenAI"
  sku_name                      = var.openai_sku_name
  public_network_access_enabled = false
  custom_subdomain_name         = "${local.prefix}-${local.environment_settings.prod_secondary.environment}-${local.environment_settings.prod_secondary.role}"

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.prod_secondary_openai[count.index].id]
  }

  customer_managed_key {
    key_vault_key_id   = azurerm_key_vault_key.prod_secondary[count.index].id
    identity_client_id = azurerm_user_assigned_identity.prod_secondary_openai[count.index].client_id
  }

  tags = local.env_tags.prod_secondary

  depends_on = [
    azurerm_role_assignment.prod_secondary_openai_cmk,
    azurerm_private_endpoint.prod_secondary_key_vault
  ]
}

resource "azurerm_private_endpoint" "prod_secondary_openai" {
  count               = local.environment_enabled.prod_secondary ? 1 : 0
  name                = "${local.prefix}-openai-pe-prod-secondary"
  location            = azurerm_resource_group.prod_secondary[count.index].location
  resource_group_name = azurerm_resource_group.prod_secondary[count.index].name
  subnet_id           = azurerm_subnet.prod_secondary_private_endpoints[count.index].id

  private_service_connection {
    name                           = "${local.prefix}-openai-psc-prod-secondary"
    private_connection_resource_id = azurerm_cognitive_account.prod_secondary[count.index].id
    subresource_names              = ["account"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name = "openai-dns"
    private_dns_zone_ids = [
      azurerm_private_dns_zone.prod_secondary["privatelink.openai.azure.com"].id,
      azurerm_private_dns_zone.prod_secondary["privatelink.cognitiveservices.azure.com"].id
    ]
  }

  tags = local.env_tags.prod_secondary

  depends_on = [
    azurerm_private_dns_zone_virtual_network_link.prod_secondary["privatelink.openai.azure.com"],
    azurerm_private_dns_zone_virtual_network_link.prod_secondary["privatelink.cognitiveservices.azure.com"],
    azurerm_subnet_network_security_group_association.prod_secondary_private_endpoints
  ]
}

resource "azurerm_cognitive_deployment" "prod_secondary" {
  for_each             = local.environment_enabled.prod_secondary ? { for model in var.allowed_models.prod_secondary : model => model } : {}
  name                 = "${each.value}-prod-secondary"
  cognitive_account_id = azurerm_cognitive_account.prod_secondary[0].id

  model {
    format  = "OpenAI"
    name    = each.value
    version = lookup(var.model_versions, each.value, "latest")
  }

  sku {
    name     = "Standard"
    capacity = 1
  }
}
