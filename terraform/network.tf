###############################################################
# Resource Groups
###############################################################
resource "azurerm_resource_group" "dev" {
  count    = local.environment_enabled.dev ? 1 : 0
  name     = local.environment_settings.dev.resource_group_name
  location = local.environment_settings.dev.region
  tags     = local.env_tags.dev
}

resource "azurerm_resource_group" "qa_primary" {
  count    = local.environment_enabled.qa_primary ? 1 : 0
  name     = local.environment_settings.qa_primary.resource_group_name
  location = local.environment_settings.qa_primary.region
  tags     = local.env_tags.qa_primary
}

resource "azurerm_resource_group" "qa_secondary" {
  count    = local.environment_enabled.qa_secondary ? 1 : 0
  name     = local.environment_settings.qa_secondary.resource_group_name
  location = local.environment_settings.qa_secondary.region
  tags     = local.env_tags.qa_secondary
}

resource "azurerm_resource_group" "prod_primary" {
  count    = local.environment_enabled.prod_primary ? 1 : 0
  name     = local.environment_settings.prod_primary.resource_group_name
  location = local.environment_settings.prod_primary.region
  tags     = local.env_tags.prod_primary
}

resource "azurerm_resource_group" "prod_secondary" {
  count    = local.environment_enabled.prod_secondary ? 1 : 0
  name     = local.environment_settings.prod_secondary.resource_group_name
  location = local.environment_settings.prod_secondary.region
  tags     = local.env_tags.prod_secondary
}

###############################################################
# Virtual Networks & Subnets (Dev)
###############################################################
resource "azurerm_virtual_network" "dev" {
  count               = local.environment_enabled.dev ? 1 : 0
  name                = local.environment_settings.dev.vnet_name
  location            = azurerm_resource_group.dev[count.index].location
  resource_group_name = azurerm_resource_group.dev[count.index].name
  address_space       = var.network_configuration.dev.address_space
  tags                = local.env_tags.dev
}

resource "azurerm_subnet" "dev_private_endpoints" {
  count                = local.environment_enabled.dev ? 1 : 0
  name                 = local.environment_settings.dev.private_endpoint_subnet
  resource_group_name  = azurerm_resource_group.dev[count.index].name
  virtual_network_name = azurerm_virtual_network.dev[count.index].name
  address_prefixes     = var.network_configuration.dev.subnets.private_endpoints

  service_endpoints = ["Microsoft.Storage"]

  private_endpoint_network_policies             = "Disabled"
  private_link_service_network_policies_enabled = true
}

resource "azurerm_subnet" "dev_ai_services" {
  count                = local.environment_enabled.dev ? 1 : 0
  name                 = local.environment_settings.dev.ai_services_subnet
  resource_group_name  = azurerm_resource_group.dev[count.index].name
  virtual_network_name = azurerm_virtual_network.dev[count.index].name
  address_prefixes     = var.network_configuration.dev.subnets.ai_services
}

resource "azurerm_subnet" "dev_management" {
  count                = local.environment_enabled.dev ? 1 : 0
  name                 = local.environment_settings.dev.management_subnet
  resource_group_name  = azurerm_resource_group.dev[count.index].name
  virtual_network_name = azurerm_virtual_network.dev[count.index].name
  address_prefixes     = var.network_configuration.dev.subnets.management
}

resource "azurerm_network_security_group" "dev_private_endpoints" {
  count               = local.environment_enabled.dev ? 1 : 0
  name                = local.environment_settings.dev.nsg_private_endpoints
  location            = azurerm_resource_group.dev[count.index].location
  resource_group_name = azurerm_resource_group.dev[count.index].name

  security_rule {
    name                       = "AllowOnPremInbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefixes    = var.onprem_ip_ranges
    destination_address_prefix = "VirtualNetwork"
  }

  security_rule {
    name                       = "DenyAllInbound"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = local.env_tags.dev
}

resource "azurerm_subnet_network_security_group_association" "dev_private_endpoints" {
  count                     = local.environment_enabled.dev ? 1 : 0
  subnet_id                 = azurerm_subnet.dev_private_endpoints[count.index].id
  network_security_group_id = azurerm_network_security_group.dev_private_endpoints[count.index].id
}

###############################################################
# Virtual Networks & Subnets (QA Primary)
###############################################################
resource "azurerm_virtual_network" "qa_primary" {
  count               = local.environment_enabled.qa_primary ? 1 : 0
  name                = local.environment_settings.qa_primary.vnet_name
  location            = azurerm_resource_group.qa_primary[count.index].location
  resource_group_name = azurerm_resource_group.qa_primary[count.index].name
  address_space       = var.network_configuration.qa_primary.address_space
  tags                = local.env_tags.qa_primary
}

resource "azurerm_subnet" "qa_primary_private_endpoints" {
  count                = local.environment_enabled.qa_primary ? 1 : 0
  name                 = local.environment_settings.qa_primary.private_endpoint_subnet
  resource_group_name  = azurerm_resource_group.qa_primary[count.index].name
  virtual_network_name = azurerm_virtual_network.qa_primary[count.index].name
  address_prefixes     = var.network_configuration.qa_primary.subnets.private_endpoints

  private_endpoint_network_policies             = "Disabled"
  private_link_service_network_policies_enabled = true
}

resource "azurerm_subnet" "qa_primary_ai_services" {
  count                = local.environment_enabled.qa_primary ? 1 : 0
  name                 = local.environment_settings.qa_primary.ai_services_subnet
  resource_group_name  = azurerm_resource_group.qa_primary[count.index].name
  virtual_network_name = azurerm_virtual_network.qa_primary[count.index].name
  address_prefixes     = var.network_configuration.qa_primary.subnets.ai_services
}

resource "azurerm_subnet" "qa_primary_management" {
  count                = local.environment_enabled.qa_primary ? 1 : 0
  name                 = local.environment_settings.qa_primary.management_subnet
  resource_group_name  = azurerm_resource_group.qa_primary[count.index].name
  virtual_network_name = azurerm_virtual_network.qa_primary[count.index].name
  address_prefixes     = var.network_configuration.qa_primary.subnets.management
}

resource "azurerm_network_security_group" "qa_primary_private_endpoints" {
  count               = local.environment_enabled.qa_primary ? 1 : 0
  name                = local.environment_settings.qa_primary.nsg_private_endpoints
  location            = azurerm_resource_group.qa_primary[count.index].location
  resource_group_name = azurerm_resource_group.qa_primary[count.index].name

  security_rule {
    name                       = "AllowOnPremInbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefixes    = var.onprem_ip_ranges
    destination_address_prefix = "VirtualNetwork"
  }

  security_rule {
    name                       = "DenyAllInbound"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = local.env_tags.qa_primary
}

resource "azurerm_subnet_network_security_group_association" "qa_primary_private_endpoints" {
  count                     = local.environment_enabled.qa_primary ? 1 : 0
  subnet_id                 = azurerm_subnet.qa_primary_private_endpoints[count.index].id
  network_security_group_id = azurerm_network_security_group.qa_primary_private_endpoints[count.index].id
}

###############################################################
# Virtual Networks & Subnets (QA Secondary)
###############################################################
resource "azurerm_virtual_network" "qa_secondary" {
  count               = local.environment_enabled.qa_secondary ? 1 : 0
  name                = local.environment_settings.qa_secondary.vnet_name
  location            = azurerm_resource_group.qa_secondary[count.index].location
  resource_group_name = azurerm_resource_group.qa_secondary[count.index].name
  address_space       = var.network_configuration.qa_secondary.address_space
  tags                = local.env_tags.qa_secondary
}

resource "azurerm_subnet" "qa_secondary_private_endpoints" {
  count                = local.environment_enabled.qa_secondary ? 1 : 0
  name                 = local.environment_settings.qa_secondary.private_endpoint_subnet
  resource_group_name  = azurerm_resource_group.qa_secondary[count.index].name
  virtual_network_name = azurerm_virtual_network.qa_secondary[count.index].name
  address_prefixes     = var.network_configuration.qa_secondary.subnets.private_endpoints

  private_endpoint_network_policies             = "Disabled"
  private_link_service_network_policies_enabled = true
}

resource "azurerm_subnet" "qa_secondary_ai_services" {
  count                = local.environment_enabled.qa_secondary ? 1 : 0
  name                 = local.environment_settings.qa_secondary.ai_services_subnet
  resource_group_name  = azurerm_resource_group.qa_secondary[count.index].name
  virtual_network_name = azurerm_virtual_network.qa_secondary[count.index].name
  address_prefixes     = var.network_configuration.qa_secondary.subnets.ai_services
}

resource "azurerm_subnet" "qa_secondary_management" {
  count                = local.environment_enabled.qa_secondary ? 1 : 0
  name                 = local.environment_settings.qa_secondary.management_subnet
  resource_group_name  = azurerm_resource_group.qa_secondary[count.index].name
  virtual_network_name = azurerm_virtual_network.qa_secondary[count.index].name
  address_prefixes     = var.network_configuration.qa_secondary.subnets.management
}

resource "azurerm_network_security_group" "qa_secondary_private_endpoints" {
  count               = local.environment_enabled.qa_secondary ? 1 : 0
  name                = local.environment_settings.qa_secondary.nsg_private_endpoints
  location            = azurerm_resource_group.qa_secondary[count.index].location
  resource_group_name = azurerm_resource_group.qa_secondary[count.index].name

  security_rule {
    name                       = "AllowOnPremInbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefixes    = var.onprem_ip_ranges
    destination_address_prefix = "VirtualNetwork"
  }

  security_rule {
    name                       = "DenyAllInbound"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = local.env_tags.qa_secondary
}

resource "azurerm_subnet_network_security_group_association" "qa_secondary_private_endpoints" {
  count                     = local.environment_enabled.qa_secondary ? 1 : 0
  subnet_id                 = azurerm_subnet.qa_secondary_private_endpoints[count.index].id
  network_security_group_id = azurerm_network_security_group.qa_secondary_private_endpoints[count.index].id
}

###############################################################
# Virtual Networks & Subnets (Prod Primary)
###############################################################
resource "azurerm_virtual_network" "prod_primary" {
  count               = local.environment_enabled.prod_primary ? 1 : 0
  name                = local.environment_settings.prod_primary.vnet_name
  location            = azurerm_resource_group.prod_primary[count.index].location
  resource_group_name = azurerm_resource_group.prod_primary[count.index].name
  address_space       = var.network_configuration.prod_primary.address_space
  tags                = local.env_tags.prod_primary
}

resource "azurerm_subnet" "prod_primary_private_endpoints" {
  count                = local.environment_enabled.prod_primary ? 1 : 0
  name                 = local.environment_settings.prod_primary.private_endpoint_subnet
  resource_group_name  = azurerm_resource_group.prod_primary[count.index].name
  virtual_network_name = azurerm_virtual_network.prod_primary[count.index].name
  address_prefixes     = var.network_configuration.prod_primary.subnets.private_endpoints

  private_endpoint_network_policies             = "Disabled"
  private_link_service_network_policies_enabled = true
}

resource "azurerm_subnet" "prod_primary_ai_services" {
  count                = local.environment_enabled.prod_primary ? 1 : 0
  name                 = local.environment_settings.prod_primary.ai_services_subnet
  resource_group_name  = azurerm_resource_group.prod_primary[count.index].name
  virtual_network_name = azurerm_virtual_network.prod_primary[count.index].name
  address_prefixes     = var.network_configuration.prod_primary.subnets.ai_services
}

resource "azurerm_subnet" "prod_primary_management" {
  count                = local.environment_enabled.prod_primary ? 1 : 0
  name                 = local.environment_settings.prod_primary.management_subnet
  resource_group_name  = azurerm_resource_group.prod_primary[count.index].name
  virtual_network_name = azurerm_virtual_network.prod_primary[count.index].name
  address_prefixes     = var.network_configuration.prod_primary.subnets.management
}

resource "azurerm_network_security_group" "prod_primary_private_endpoints" {
  count               = local.environment_enabled.prod_primary ? 1 : 0
  name                = local.environment_settings.prod_primary.nsg_private_endpoints
  location            = azurerm_resource_group.prod_primary[count.index].location
  resource_group_name = azurerm_resource_group.prod_primary[count.index].name

  security_rule {
    name                       = "AllowOnPremInbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefixes    = var.onprem_ip_ranges
    destination_address_prefix = "VirtualNetwork"
  }

  security_rule {
    name                       = "DenyAllInbound"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = local.env_tags.prod_primary
}

resource "azurerm_subnet_network_security_group_association" "prod_primary_private_endpoints" {
  count                     = local.environment_enabled.prod_primary ? 1 : 0
  subnet_id                 = azurerm_subnet.prod_primary_private_endpoints[count.index].id
  network_security_group_id = azurerm_network_security_group.prod_primary_private_endpoints[count.index].id
}

###############################################################
# Virtual Networks & Subnets (Prod Secondary)
###############################################################
resource "azurerm_virtual_network" "prod_secondary" {
  count               = local.environment_enabled.prod_secondary ? 1 : 0
  name                = local.environment_settings.prod_secondary.vnet_name
  location            = azurerm_resource_group.prod_secondary[count.index].location
  resource_group_name = azurerm_resource_group.prod_secondary[count.index].name
  address_space       = var.network_configuration.prod_secondary.address_space
  tags                = local.env_tags.prod_secondary
}

resource "azurerm_subnet" "prod_secondary_private_endpoints" {
  count                = local.environment_enabled.prod_secondary ? 1 : 0
  name                 = local.environment_settings.prod_secondary.private_endpoint_subnet
  resource_group_name  = azurerm_resource_group.prod_secondary[count.index].name
  virtual_network_name = azurerm_virtual_network.prod_secondary[count.index].name
  address_prefixes     = var.network_configuration.prod_secondary.subnets.private_endpoints

  private_endpoint_network_policies             = "Disabled"
  private_link_service_network_policies_enabled = true
}

resource "azurerm_subnet" "prod_secondary_ai_services" {
  count                = local.environment_enabled.prod_secondary ? 1 : 0
  name                 = local.environment_settings.prod_secondary.ai_services_subnet
  resource_group_name  = azurerm_resource_group.prod_secondary[count.index].name
  virtual_network_name = azurerm_virtual_network.prod_secondary[count.index].name
  address_prefixes     = var.network_configuration.prod_secondary.subnets.ai_services
}

resource "azurerm_subnet" "prod_secondary_management" {
  count                = local.environment_enabled.prod_secondary ? 1 : 0
  name                 = local.environment_settings.prod_secondary.management_subnet
  resource_group_name  = azurerm_resource_group.prod_secondary[count.index].name
  virtual_network_name = azurerm_virtual_network.prod_secondary[count.index].name
  address_prefixes     = var.network_configuration.prod_secondary.subnets.management
}

resource "azurerm_network_security_group" "prod_secondary_private_endpoints" {
  count               = local.environment_enabled.prod_secondary ? 1 : 0
  name                = local.environment_settings.prod_secondary.nsg_private_endpoints
  location            = azurerm_resource_group.prod_secondary[count.index].location
  resource_group_name = azurerm_resource_group.prod_secondary[count.index].name

  security_rule {
    name                       = "AllowOnPremInbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefixes    = var.onprem_ip_ranges
    destination_address_prefix = "VirtualNetwork"
  }

  security_rule {
    name                       = "DenyAllInbound"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = local.env_tags.prod_secondary
}

resource "azurerm_subnet_network_security_group_association" "prod_secondary_private_endpoints" {
  count                     = local.environment_enabled.prod_secondary ? 1 : 0
  subnet_id                 = azurerm_subnet.prod_secondary_private_endpoints[count.index].id
  network_security_group_id = azurerm_network_security_group.prod_secondary_private_endpoints[count.index].id
}
