locals {
  lower_customer = lower(var.customer)
  lower_app      = lower(var.app_name)
  prefix         = "${local.lower_customer}-${local.lower_app}"
  compact_prefix = substr(replace(local.prefix, "-", ""), 0, 16)

  all_environment_keys = [
    "dev",
    "qa_primary",
    "qa_secondary",
    "prod_primary",
    "prod_secondary"
  ]

  requested_environment_keys = length(var.enabled_environments) == 0 ? local.all_environment_keys : distinct([for env in var.enabled_environments : lower(env)])

  environment_enabled = {
    for env_key in local.all_environment_keys :
    env_key => contains(local.requested_environment_keys, env_key)
  }

  environment_codes = {
    dev            = "dev"
    qa_primary     = "qap"
    qa_secondary   = "qas"
    prod_primary   = "prp"
    prod_secondary = "prs"
  }

  environment_settings = {
    dev = {
      environment                 = "dev"
      role                        = "single"
      region                      = var.dev_region
      resource_group_name         = "${local.prefix}-rg-dev-${var.dev_region}"
      vnet_name                   = "${local.prefix}-vnet-dev-${var.dev_region}"
      private_endpoint_subnet     = "${local.prefix}-snet-pe-dev-${var.dev_region}"
      ai_services_subnet          = "${local.prefix}-snet-ai-dev-${var.dev_region}"
      management_subnet           = "${local.prefix}-snet-mgmt-dev-${var.dev_region}"
      nsg_private_endpoints       = "${local.prefix}-nsg-pe-dev-${var.dev_region}"
      storage_account_name        = substr(lower("st${local.compact_prefix}${local.environment_codes.dev}"), 0, 24)
      key_vault_name              = substr(lower("${local.compact_prefix}kv${local.environment_codes.dev}"), 0, 24)
      openai_account_name         = "${local.prefix}-openai-dev-${var.dev_region}"
      log_analytics_workspace     = "${local.prefix}-law-dev-${var.dev_region}"
      network_watcher_name        = "${local.prefix}-nw-dev-${var.dev_region}"
      private_endpoint_connection = "${local.prefix}-pe-dev-${var.dev_region}"
    }
    qa_primary = {
      environment                 = "qa"
      role                        = "primary"
      region                      = var.qa_primary_region
      resource_group_name         = "${local.prefix}-rg-qa-primary-${var.qa_primary_region}"
      vnet_name                   = "${local.prefix}-vnet-qa-primary-${var.qa_primary_region}"
      private_endpoint_subnet     = "${local.prefix}-snet-pe-qa-primary-${var.qa_primary_region}"
      ai_services_subnet          = "${local.prefix}-snet-ai-qa-primary-${var.qa_primary_region}"
      management_subnet           = "${local.prefix}-snet-mgmt-qa-primary-${var.qa_primary_region}"
      nsg_private_endpoints       = "${local.prefix}-nsg-pe-qa-primary-${var.qa_primary_region}"
      storage_account_name        = substr(lower("st${local.compact_prefix}${local.environment_codes.qa_primary}"), 0, 24)
      key_vault_name              = substr(lower("${local.compact_prefix}kv${local.environment_codes.qa_primary}"), 0, 24)
      openai_account_name         = "${local.prefix}-openai-qa-primary-${var.qa_primary_region}"
      log_analytics_workspace     = "${local.prefix}-law-qa-primary-${var.qa_primary_region}"
      network_watcher_name        = "${local.prefix}-nw-qa-primary-${var.qa_primary_region}"
      private_endpoint_connection = "${local.prefix}-pe-qa-primary-${var.qa_primary_region}"
    }
    qa_secondary = {
      environment                 = "qa"
      role                        = "secondary"
      region                      = var.qa_secondary_region
      resource_group_name         = "${local.prefix}-rg-qa-secondary-${var.qa_secondary_region}"
      vnet_name                   = "${local.prefix}-vnet-qa-secondary-${var.qa_secondary_region}"
      private_endpoint_subnet     = "${local.prefix}-snet-pe-qa-secondary-${var.qa_secondary_region}"
      ai_services_subnet          = "${local.prefix}-snet-ai-qa-secondary-${var.qa_secondary_region}"
      management_subnet           = "${local.prefix}-snet-mgmt-qa-secondary-${var.qa_secondary_region}"
      nsg_private_endpoints       = "${local.prefix}-nsg-pe-qa-secondary-${var.qa_secondary_region}"
      storage_account_name        = substr(lower("st${local.compact_prefix}${local.environment_codes.qa_secondary}"), 0, 24)
      key_vault_name              = substr(lower("${local.compact_prefix}kv${local.environment_codes.qa_secondary}"), 0, 24)
      openai_account_name         = "${local.prefix}-openai-qa-secondary-${var.qa_secondary_region}"
      log_analytics_workspace     = "${local.prefix}-law-qa-secondary-${var.qa_secondary_region}"
      network_watcher_name        = "${local.prefix}-nw-qa-secondary-${var.qa_secondary_region}"
      private_endpoint_connection = "${local.prefix}-pe-qa-secondary-${var.qa_secondary_region}"
    }
    prod_primary = {
      environment                 = "prod"
      role                        = "primary"
      region                      = var.prod_primary_region
      resource_group_name         = "${local.prefix}-rg-prod-primary-${var.prod_primary_region}"
      vnet_name                   = "${local.prefix}-vnet-prod-primary-${var.prod_primary_region}"
      private_endpoint_subnet     = "${local.prefix}-snet-pe-prod-primary-${var.prod_primary_region}"
      ai_services_subnet          = "${local.prefix}-snet-ai-prod-primary-${var.prod_primary_region}"
      management_subnet           = "${local.prefix}-snet-mgmt-prod-primary-${var.prod_primary_region}"
      nsg_private_endpoints       = "${local.prefix}-nsg-pe-prod-primary-${var.prod_primary_region}"
      storage_account_name        = substr(lower("st${local.compact_prefix}${local.environment_codes.prod_primary}"), 0, 24)
      key_vault_name              = substr(lower("${local.compact_prefix}kv${local.environment_codes.prod_primary}"), 0, 24)
      openai_account_name         = "${local.prefix}-openai-prod-primary-${var.prod_primary_region}"
      log_analytics_workspace     = "${local.prefix}-law-prod-primary-${var.prod_primary_region}"
      network_watcher_name        = "${local.prefix}-nw-prod-primary-${var.prod_primary_region}"
      private_endpoint_connection = "${local.prefix}-pe-prod-primary-${var.prod_primary_region}"
    }
    prod_secondary = {
      environment                 = "prod"
      role                        = "secondary"
      region                      = var.prod_secondary_region
      resource_group_name         = "${local.prefix}-rg-prod-secondary-${var.prod_secondary_region}"
      vnet_name                   = "${local.prefix}-vnet-prod-secondary-${var.prod_secondary_region}"
      private_endpoint_subnet     = "${local.prefix}-snet-pe-prod-secondary-${var.prod_secondary_region}"
      ai_services_subnet          = "${local.prefix}-snet-ai-prod-secondary-${var.prod_secondary_region}"
      management_subnet           = "${local.prefix}-snet-mgmt-prod-secondary-${var.prod_secondary_region}"
      nsg_private_endpoints       = "${local.prefix}-nsg-pe-prod-secondary-${var.prod_secondary_region}"
      storage_account_name        = substr(lower("st${local.compact_prefix}${local.environment_codes.prod_secondary}"), 0, 24)
      key_vault_name              = substr(lower("${local.compact_prefix}kv${local.environment_codes.prod_secondary}"), 0, 24)
      openai_account_name         = "${local.prefix}-openai-prod-secondary-${var.prod_secondary_region}"
      log_analytics_workspace     = "${local.prefix}-law-prod-secondary-${var.prod_secondary_region}"
      network_watcher_name        = "${local.prefix}-nw-prod-secondary-${var.prod_secondary_region}"
      private_endpoint_connection = "${local.prefix}-pe-prod-secondary-${var.prod_secondary_region}"
    }
  }

  private_dns_zone_names = [
    "privatelink.vaultcore.azure.net",
    "privatelink.blob.core.windows.net",
    "privatelink.file.core.windows.net",
    "privatelink.queue.core.windows.net",
    "privatelink.table.core.windows.net",
    "privatelink.openai.azure.com",
    "privatelink.cognitiveservices.azure.com"
  ]

  common_tags = merge(
    var.tags,
    {
      workload    = local.lower_app
      customer    = local.lower_customer
      project     = "${local.lower_customer}-${local.lower_app}"
      managed_by  = "terraform"
      compliance  = "regulated-industry"
      landingzone = "azure-openai"
    }
  )

  env_tags = {
    dev            = merge(local.common_tags, { environment = "dev", role = "single", region = var.dev_region })
    qa_primary     = merge(local.common_tags, { environment = "qa", role = "primary", region = var.qa_primary_region })
    qa_secondary   = merge(local.common_tags, { environment = "qa", role = "secondary", region = var.qa_secondary_region })
    prod_primary   = merge(local.common_tags, { environment = "prod", role = "primary", region = var.prod_primary_region })
    prod_secondary = merge(local.common_tags, { environment = "prod", role = "secondary", region = var.prod_secondary_region })
  }

  cmk_required = {
    dev            = var.enable_demo_mode ? false : true
    qa_primary     = true
    qa_secondary   = true
    prod_primary   = true
    prod_secondary = true
  }
}
