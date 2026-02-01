locals {
  monitoring_env_order = [
    "dev",
    "qa_primary",
    "qa_secondary",
    "prod_primary",
    "prod_secondary"
  ]

  monitoring_env_details = {
    dev = {
      region  = local.environment_settings.dev.region
      rg_name = local.environment_enabled.dev ? azurerm_resource_group.dev[0].name : local.environment_settings.dev.resource_group_name
    }
    qa_primary = {
      region  = local.environment_settings.qa_primary.region
      rg_name = local.environment_enabled.qa_primary ? azurerm_resource_group.qa_primary[0].name : local.environment_settings.qa_primary.resource_group_name
    }
    qa_secondary = {
      region  = local.environment_settings.qa_secondary.region
      rg_name = local.environment_enabled.qa_secondary ? azurerm_resource_group.qa_secondary[0].name : local.environment_settings.qa_secondary.resource_group_name
    }
    prod_primary = {
      region  = local.environment_settings.prod_primary.region
      rg_name = local.environment_enabled.prod_primary ? azurerm_resource_group.prod_primary[0].name : local.environment_settings.prod_primary.resource_group_name
    }
    prod_secondary = {
      region  = local.environment_settings.prod_secondary.region
      rg_name = local.environment_enabled.prod_secondary ? azurerm_resource_group.prod_secondary[0].name : local.environment_settings.prod_secondary.resource_group_name
    }
  }

  monitoring_active_envs = [for env_key in local.monitoring_env_order : env_key if local.environment_enabled[env_key]]

  monitoring_env_regions = [for env_key in local.monitoring_active_envs : local.monitoring_env_details[env_key].region]

  monitoring_region_hosts = {
    for idx, env_key in local.monitoring_active_envs :
    local.monitoring_env_details[env_key].region => merge(
      local.monitoring_env_details[env_key],
      {
        env_key      = env_key
        watcher_name = local.environment_settings[env_key].network_watcher_name
      }
    ) if index(local.monitoring_env_regions, local.monitoring_env_details[env_key].region) == idx
  }
}

###############################################################
# Diagnostic Settings - Key Vault
###############################################################
resource "azurerm_monitor_diagnostic_setting" "dev_key_vault" {
  count                     = local.environment_enabled.dev ? 1 : 0
  name                       = "${local.prefix}-kv-diag-dev"
  target_resource_id         = azurerm_key_vault.dev[count.index].id
  storage_account_id         = azapi_resource.dev_storage[count.index].id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.dev[count.index].id

  enabled_log { category = "AuditEvent" }

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_monitor_diagnostic_setting" "qa_primary_key_vault" {
  count                     = local.environment_enabled.qa_primary ? 1 : 0
  name                       = "${local.prefix}-kv-diag-qa-primary"
  target_resource_id         = azurerm_key_vault.qa_primary[count.index].id
  storage_account_id         = azurerm_storage_account.qa_primary[count.index].id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.qa_primary[count.index].id

  enabled_log { category = "AuditEvent" }

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_monitor_diagnostic_setting" "qa_secondary_key_vault" {
  count                     = local.environment_enabled.qa_secondary ? 1 : 0
  name                       = "${local.prefix}-kv-diag-qa-secondary"
  target_resource_id         = azurerm_key_vault.qa_secondary[count.index].id
  storage_account_id         = azurerm_storage_account.qa_secondary[count.index].id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.qa_secondary[count.index].id

  enabled_log { category = "AuditEvent" }

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_monitor_diagnostic_setting" "prod_primary_key_vault" {
  count                     = local.environment_enabled.prod_primary ? 1 : 0
  name                       = "${local.prefix}-kv-diag-prod-primary"
  target_resource_id         = azurerm_key_vault.prod_primary[count.index].id
  storage_account_id         = azurerm_storage_account.prod_primary[count.index].id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.prod_primary[count.index].id

  enabled_log { category = "AuditEvent" }

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_monitor_diagnostic_setting" "prod_secondary_key_vault" {
  count                     = local.environment_enabled.prod_secondary ? 1 : 0
  name                       = "${local.prefix}-kv-diag-prod-secondary"
  target_resource_id         = azurerm_key_vault.prod_secondary[count.index].id
  storage_account_id         = azurerm_storage_account.prod_secondary[count.index].id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.prod_secondary[count.index].id

  enabled_log { category = "AuditEvent" }

  enabled_metric {
    category = "AllMetrics"
  }
}

###############################################################
# Diagnostic Settings - Storage Accounts
###############################################################
resource "azurerm_monitor_diagnostic_setting" "dev_storage" {
  count                     = local.environment_enabled.dev ? 1 : 0
  name                       = "${local.prefix}-st-diag-dev"
  target_resource_id         = azapi_resource.dev_storage[count.index].id
  storage_account_id         = azapi_resource.dev_storage[count.index].id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.dev[count.index].id

  enabled_metric {
    category = "Transaction"
  }

  enabled_metric {
    category = "Capacity"
  }
}

resource "azurerm_monitor_diagnostic_setting" "qa_primary_storage" {
  count                     = local.environment_enabled.qa_primary ? 1 : 0
  name                       = "${local.prefix}-st-diag-qa-primary"
  target_resource_id         = azurerm_storage_account.qa_primary[count.index].id
  storage_account_id         = azurerm_storage_account.qa_primary[count.index].id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.qa_primary[count.index].id

  enabled_metric {
    category = "Transaction"
  }

  enabled_metric {
    category = "Capacity"
  }
}

resource "azurerm_monitor_diagnostic_setting" "qa_secondary_storage" {
  count                     = local.environment_enabled.qa_secondary ? 1 : 0
  name                       = "${local.prefix}-st-diag-qa-secondary"
  target_resource_id         = azurerm_storage_account.qa_secondary[count.index].id
  storage_account_id         = azurerm_storage_account.qa_secondary[count.index].id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.qa_secondary[count.index].id

  enabled_metric {
    category = "Transaction"
  }

  enabled_metric {
    category = "Capacity"
  }
}

resource "azurerm_monitor_diagnostic_setting" "prod_primary_storage" {
  count                     = local.environment_enabled.prod_primary ? 1 : 0
  name                       = "${local.prefix}-st-diag-prod-primary"
  target_resource_id         = azurerm_storage_account.prod_primary[count.index].id
  storage_account_id         = azurerm_storage_account.prod_primary[count.index].id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.prod_primary[count.index].id

  enabled_metric {
    category = "Transaction"
  }

  enabled_metric {
    category = "Capacity"
  }
}

resource "azurerm_monitor_diagnostic_setting" "prod_secondary_storage" {
  count                     = local.environment_enabled.prod_secondary ? 1 : 0
  name                       = "${local.prefix}-st-diag-prod-secondary"
  target_resource_id         = azurerm_storage_account.prod_secondary[count.index].id
  storage_account_id         = azurerm_storage_account.prod_secondary[count.index].id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.prod_secondary[count.index].id

  enabled_metric {
    category = "Transaction"
  }

  enabled_metric {
    category = "Capacity"
  }
}

###############################################################
# Diagnostic Settings - Azure OpenAI (Cognitive Accounts)
###############################################################
resource "azurerm_monitor_diagnostic_setting" "dev_openai" {
  count                     = local.environment_enabled.dev ? 1 : 0
  name                       = "${local.prefix}-openai-diag-dev"
  target_resource_id         = azurerm_cognitive_account.dev[count.index].id
  storage_account_id         = azapi_resource.dev_storage[count.index].id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.dev[count.index].id

  enabled_log { category = "Audit" }
  enabled_log { category = "RequestResponse" }
  enabled_log { category = "Trace" }

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_monitor_diagnostic_setting" "qa_primary_openai" {
  count                     = local.environment_enabled.qa_primary ? 1 : 0
  name                       = "${local.prefix}-openai-diag-qa-primary"
  target_resource_id         = azurerm_cognitive_account.qa_primary[count.index].id
  storage_account_id         = azurerm_storage_account.qa_primary[count.index].id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.qa_primary[count.index].id

  enabled_log { category = "Audit" }
  enabled_log { category = "RequestResponse" }
  enabled_log { category = "Trace" }

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_monitor_diagnostic_setting" "qa_secondary_openai" {
  count                     = local.environment_enabled.qa_secondary ? 1 : 0
  name                       = "${local.prefix}-openai-diag-qa-secondary"
  target_resource_id         = azurerm_cognitive_account.qa_secondary[count.index].id
  storage_account_id         = azurerm_storage_account.qa_secondary[count.index].id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.qa_secondary[count.index].id

  enabled_log { category = "Audit" }
  enabled_log { category = "RequestResponse" }
  enabled_log { category = "Trace" }

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_monitor_diagnostic_setting" "prod_primary_openai" {
  count                     = local.environment_enabled.prod_primary ? 1 : 0
  name                       = "${local.prefix}-openai-diag-prod-primary"
  target_resource_id         = azurerm_cognitive_account.prod_primary[count.index].id
  storage_account_id         = azurerm_storage_account.prod_primary[count.index].id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.prod_primary[count.index].id

  enabled_log { category = "Audit" }
  enabled_log { category = "RequestResponse" }
  enabled_log { category = "Trace" }

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_monitor_diagnostic_setting" "prod_secondary_openai" {
  count                     = local.environment_enabled.prod_secondary ? 1 : 0
  name                       = "${local.prefix}-openai-diag-prod-secondary"
  target_resource_id         = azurerm_cognitive_account.prod_secondary[count.index].id
  storage_account_id         = azurerm_storage_account.prod_secondary[count.index].id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.prod_secondary[count.index].id

  enabled_log { category = "Audit" }
  enabled_log { category = "RequestResponse" }
  enabled_log { category = "Trace" }

  enabled_metric {
    category = "AllMetrics"
  }
}

###############################################################
# Log Analytics Workspaces (per environment)
###############################################################
resource "azurerm_log_analytics_workspace" "dev" {
  count               = local.environment_enabled.dev ? 1 : 0
  name                = local.environment_settings.dev.log_analytics_workspace
  location            = azurerm_resource_group.dev[count.index].location
  resource_group_name = azurerm_resource_group.dev[count.index].name
  sku                 = var.log_analytics_workspace_sku
  retention_in_days   = var.log_analytics_retention_days
  tags                = local.env_tags.dev
}

resource "azurerm_log_analytics_workspace" "qa_primary" {
  count               = local.environment_enabled.qa_primary ? 1 : 0
  name                = local.environment_settings.qa_primary.log_analytics_workspace
  location            = azurerm_resource_group.qa_primary[count.index].location
  resource_group_name = azurerm_resource_group.qa_primary[count.index].name
  sku                 = var.log_analytics_workspace_sku
  retention_in_days   = var.log_analytics_retention_days
  tags                = local.env_tags.qa_primary
}

resource "azurerm_log_analytics_workspace" "qa_secondary" {
  count               = local.environment_enabled.qa_secondary ? 1 : 0
  name                = local.environment_settings.qa_secondary.log_analytics_workspace
  location            = azurerm_resource_group.qa_secondary[count.index].location
  resource_group_name = azurerm_resource_group.qa_secondary[count.index].name
  sku                 = var.log_analytics_workspace_sku
  retention_in_days   = var.log_analytics_retention_days
  tags                = local.env_tags.qa_secondary
}

resource "azurerm_log_analytics_workspace" "prod_primary" {
  count               = local.environment_enabled.prod_primary ? 1 : 0
  name                = local.environment_settings.prod_primary.log_analytics_workspace
  location            = azurerm_resource_group.prod_primary[count.index].location
  resource_group_name = azurerm_resource_group.prod_primary[count.index].name
  sku                 = var.log_analytics_workspace_sku
  retention_in_days   = var.log_analytics_retention_days
  tags                = local.env_tags.prod_primary
}

resource "azurerm_log_analytics_workspace" "prod_secondary" {
  count               = local.environment_enabled.prod_secondary ? 1 : 0
  name                = local.environment_settings.prod_secondary.log_analytics_workspace
  location            = azurerm_resource_group.prod_secondary[count.index].location
  resource_group_name = azurerm_resource_group.prod_secondary[count.index].name
  sku                 = var.log_analytics_workspace_sku
  retention_in_days   = var.log_analytics_retention_days
  tags                = local.env_tags.prod_secondary
}

###############################################################
# Network Watchers (unique per Azure region)
###############################################################
resource "azurerm_network_watcher" "regional" {
  for_each = local.monitoring_region_hosts

  name                = each.value.watcher_name
  location            = each.key
  resource_group_name = each.value.rg_name
}

###############################################################
# NSG Flow Logs
###############################################################
# Azure retired creation of classic NSG flow logs on 30 June 2025.
# The retired resources were removed to keep terraform plans valid.
