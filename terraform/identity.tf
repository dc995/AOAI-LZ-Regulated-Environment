resource "azurerm_user_assigned_identity" "dev_storage" {
  count               = local.environment_enabled.dev ? 1 : 0
  name                = "${local.prefix}-uami-storage-dev"
  location            = azurerm_resource_group.dev[count.index].location
  resource_group_name = azurerm_resource_group.dev[count.index].name
  tags                = local.env_tags.dev
}

resource "azurerm_user_assigned_identity" "dev_openai" {
  count               = local.environment_enabled.dev ? 1 : 0
  name                = "${local.prefix}-uami-openai-dev"
  location            = azurerm_resource_group.dev[count.index].location
  resource_group_name = azurerm_resource_group.dev[count.index].name
  tags                = local.env_tags.dev
}

resource "azurerm_user_assigned_identity" "qa_primary_storage" {
  count               = local.environment_enabled.qa_primary ? 1 : 0
  name                = "${local.prefix}-uami-storage-qa-primary"
  location            = azurerm_resource_group.qa_primary[count.index].location
  resource_group_name = azurerm_resource_group.qa_primary[count.index].name
  tags                = local.env_tags.qa_primary
}

resource "azurerm_user_assigned_identity" "qa_primary_openai" {
  count               = local.environment_enabled.qa_primary ? 1 : 0
  name                = "${local.prefix}-uami-openai-qa-primary"
  location            = azurerm_resource_group.qa_primary[count.index].location
  resource_group_name = azurerm_resource_group.qa_primary[count.index].name
  tags                = local.env_tags.qa_primary
}

resource "azurerm_user_assigned_identity" "qa_secondary_storage" {
  count               = local.environment_enabled.qa_secondary ? 1 : 0
  name                = "${local.prefix}-uami-storage-qa-secondary"
  location            = azurerm_resource_group.qa_secondary[count.index].location
  resource_group_name = azurerm_resource_group.qa_secondary[count.index].name
  tags                = local.env_tags.qa_secondary
}

resource "azurerm_user_assigned_identity" "qa_secondary_openai" {
  count               = local.environment_enabled.qa_secondary ? 1 : 0
  name                = "${local.prefix}-uami-openai-qa-secondary"
  location            = azurerm_resource_group.qa_secondary[count.index].location
  resource_group_name = azurerm_resource_group.qa_secondary[count.index].name
  tags                = local.env_tags.qa_secondary
}

resource "azurerm_user_assigned_identity" "prod_primary_storage" {
  count               = local.environment_enabled.prod_primary ? 1 : 0
  name                = "${local.prefix}-uami-storage-prod-primary"
  location            = azurerm_resource_group.prod_primary[count.index].location
  resource_group_name = azurerm_resource_group.prod_primary[count.index].name
  tags                = local.env_tags.prod_primary
}

resource "azurerm_user_assigned_identity" "prod_primary_openai" {
  count               = local.environment_enabled.prod_primary ? 1 : 0
  name                = "${local.prefix}-uami-openai-prod-primary"
  location            = azurerm_resource_group.prod_primary[count.index].location
  resource_group_name = azurerm_resource_group.prod_primary[count.index].name
  tags                = local.env_tags.prod_primary
}

resource "azurerm_user_assigned_identity" "prod_secondary_storage" {
  count               = local.environment_enabled.prod_secondary ? 1 : 0
  name                = "${local.prefix}-uami-storage-prod-secondary"
  location            = azurerm_resource_group.prod_secondary[count.index].location
  resource_group_name = azurerm_resource_group.prod_secondary[count.index].name
  tags                = local.env_tags.prod_secondary
}

resource "azurerm_user_assigned_identity" "prod_secondary_openai" {
  count               = local.environment_enabled.prod_secondary ? 1 : 0
  name                = "${local.prefix}-uami-openai-prod-secondary"
  location            = azurerm_resource_group.prod_secondary[count.index].location
  resource_group_name = azurerm_resource_group.prod_secondary[count.index].name
  tags                = local.env_tags.prod_secondary
}
