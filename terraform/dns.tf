locals {
  dns_zone_map = { for zone in local.private_dns_zone_names : zone => zone }
  dns_zone_short_names = {
    for zone in local.private_dns_zone_names :
    zone => substr(replace(replace(replace(zone, "privatelink.", "pl-"), ".azure.com", "-az"), ".windows.net", "-wn"), 0, 20)
  }
  vnet_link_name_prefix = {
    dev           = substr(local.environment_settings.dev.vnet_name, 0, 32)
    qa_primary    = substr(local.environment_settings.qa_primary.vnet_name, 0, 32)
    qa_secondary  = substr(local.environment_settings.qa_secondary.vnet_name, 0, 32)
    prod_primary  = substr(local.environment_settings.prod_primary.vnet_name, 0, 32)
    prod_secondary = substr(local.environment_settings.prod_secondary.vnet_name, 0, 32)
  }
}

###############################
# Dev Private DNS Zones
###############################
resource "azurerm_private_dns_zone" "dev" {
  for_each            = local.environment_enabled.dev ? local.dns_zone_map : {}
  name                = each.value
  resource_group_name = azurerm_resource_group.dev[0].name
  tags                = local.env_tags.dev
}

resource "azurerm_private_dns_zone_virtual_network_link" "dev" {
  for_each              = local.environment_enabled.dev ? local.dns_zone_map : {}
  name                  = "${local.vnet_link_name_prefix.dev}-${local.dns_zone_short_names[each.key]}-ln"
  resource_group_name   = azurerm_resource_group.dev[0].name
  private_dns_zone_name = azurerm_private_dns_zone.dev[each.key].name
  virtual_network_id    = azurerm_virtual_network.dev[0].id
  registration_enabled  = false
}

###############################
# QA Primary Private DNS Zones
###############################
resource "azurerm_private_dns_zone" "qa_primary" {
  for_each            = local.environment_enabled.qa_primary ? local.dns_zone_map : {}
  name                = each.value
  resource_group_name = azurerm_resource_group.qa_primary[0].name
  tags                = local.env_tags.qa_primary
}

resource "azurerm_private_dns_zone_virtual_network_link" "qa_primary" {
  for_each              = local.environment_enabled.qa_primary ? local.dns_zone_map : {}
  name                  = "${local.vnet_link_name_prefix.qa_primary}-${local.dns_zone_short_names[each.key]}-ln"
  resource_group_name   = azurerm_resource_group.qa_primary[0].name
  private_dns_zone_name = azurerm_private_dns_zone.qa_primary[each.key].name
  virtual_network_id    = azurerm_virtual_network.qa_primary[0].id
  registration_enabled  = false
}

###############################
# QA Secondary Private DNS Zones
###############################
resource "azurerm_private_dns_zone" "qa_secondary" {
  for_each            = local.environment_enabled.qa_secondary ? local.dns_zone_map : {}
  name                = each.value
  resource_group_name = azurerm_resource_group.qa_secondary[0].name
  tags                = local.env_tags.qa_secondary
}

resource "azurerm_private_dns_zone_virtual_network_link" "qa_secondary" {
  for_each              = local.environment_enabled.qa_secondary ? local.dns_zone_map : {}
  name                  = "${local.vnet_link_name_prefix.qa_secondary}-${local.dns_zone_short_names[each.key]}-ln"
  resource_group_name   = azurerm_resource_group.qa_secondary[0].name
  private_dns_zone_name = azurerm_private_dns_zone.qa_secondary[each.key].name
  virtual_network_id    = azurerm_virtual_network.qa_secondary[0].id
  registration_enabled  = false
}

###############################
# Prod Primary Private DNS Zones
###############################
resource "azurerm_private_dns_zone" "prod_primary" {
  for_each            = local.environment_enabled.prod_primary ? local.dns_zone_map : {}
  name                = each.value
  resource_group_name = azurerm_resource_group.prod_primary[0].name
  tags                = local.env_tags.prod_primary
}

resource "azurerm_private_dns_zone_virtual_network_link" "prod_primary" {
  for_each              = local.environment_enabled.prod_primary ? local.dns_zone_map : {}
  name                  = "${local.vnet_link_name_prefix.prod_primary}-${local.dns_zone_short_names[each.key]}-ln"
  resource_group_name   = azurerm_resource_group.prod_primary[0].name
  private_dns_zone_name = azurerm_private_dns_zone.prod_primary[each.key].name
  virtual_network_id    = azurerm_virtual_network.prod_primary[0].id
  registration_enabled  = false
}

###############################
# Prod Secondary Private DNS Zones
###############################
resource "azurerm_private_dns_zone" "prod_secondary" {
  for_each            = local.environment_enabled.prod_secondary ? local.dns_zone_map : {}
  name                = each.value
  resource_group_name = azurerm_resource_group.prod_secondary[0].name
  tags                = local.env_tags.prod_secondary
}

resource "azurerm_private_dns_zone_virtual_network_link" "prod_secondary" {
  for_each              = local.environment_enabled.prod_secondary ? local.dns_zone_map : {}
  name                  = "${local.vnet_link_name_prefix.prod_secondary}-${local.dns_zone_short_names[each.key]}-ln"
  resource_group_name   = azurerm_resource_group.prod_secondary[0].name
  private_dns_zone_name = azurerm_private_dns_zone.prod_secondary[each.key].name
  virtual_network_id    = azurerm_virtual_network.prod_secondary[0].id
  registration_enabled  = false
}
