variable "customer" {
  description = "Three to six character customer code (lowercase)."
  type        = string
}

variable "app_name" {
  description = "Three to twelve character application name (lowercase, no spaces)."
  type        = string
}

variable "dev_region" {
  description = "Azure region for the dev environment (single region)."
  type        = string
  default     = "eastus2"
}

variable "qa_primary_region" {
  description = "Primary Azure region for the QA environment."
  type        = string
  default     = "eastus2"
}

variable "qa_secondary_region" {
  description = "Secondary Azure region for the QA environment."
  type        = string
  default     = "westus2"
}

variable "prod_primary_region" {
  description = "Primary Azure region for the prod environment."
  type        = string
  default     = "eastus2"
}

variable "prod_secondary_region" {
  description = "Secondary Azure region for the prod environment."
  type        = string
  default     = "westus2"
}

variable "network_configuration" {
  description = "Network configuration per environment/region combination."
  type = object({
    dev = object({
      address_space = list(string)
      subnets = object({
        private_endpoints = list(string)
        ai_services       = list(string)
        management        = list(string)
      })
    })
    qa_primary = object({
      address_space = list(string)
      subnets = object({
        private_endpoints = list(string)
        ai_services       = list(string)
        management        = list(string)
      })
    })
    qa_secondary = object({
      address_space = list(string)
      subnets = object({
        private_endpoints = list(string)
        ai_services       = list(string)
        management        = list(string)
      })
    })
    prod_primary = object({
      address_space = list(string)
      subnets = object({
        private_endpoints = list(string)
        ai_services       = list(string)
        management        = list(string)
      })
    })
    prod_secondary = object({
      address_space = list(string)
      subnets = object({
        private_endpoints = list(string)
        ai_services       = list(string)
        management        = list(string)
      })
    })
  })
  default = {
    dev = {
      address_space = ["10.120.0.0/16"]
      subnets = {
        private_endpoints = ["10.120.1.0/27"]
        ai_services       = ["10.120.2.0/24"]
        management        = ["10.120.3.0/27"]
      }
    }
    qa_primary = {
      address_space = ["10.121.0.0/16"]
      subnets = {
        private_endpoints = ["10.121.1.0/27"]
        ai_services       = ["10.121.2.0/24"]
        management        = ["10.121.3.0/27"]
      }
    }
    qa_secondary = {
      address_space = ["10.122.0.0/16"]
      subnets = {
        private_endpoints = ["10.122.1.0/27"]
        ai_services       = ["10.122.2.0/24"]
        management        = ["10.122.3.0/27"]
      }
    }
    prod_primary = {
      address_space = ["10.123.0.0/16"]
      subnets = {
        private_endpoints = ["10.123.1.0/27"]
        ai_services       = ["10.123.2.0/24"]
        management        = ["10.123.3.0/27"]
      }
    }
    prod_secondary = {
      address_space = ["10.124.0.0/16"]
      subnets = {
        private_endpoints = ["10.124.1.0/27"]
        ai_services       = ["10.124.2.0/24"]
        management        = ["10.124.3.0/27"]
      }
    }
  }
}

variable "onprem_ip_ranges" {
  description = "List of on-premises CIDR ranges allowed to reach private endpoints."
  type        = list(string)
  default     = ["192.168.0.0/16"]
}

variable "tags" {
  description = "Common tags applied to every resource."
  type        = map(string)
  default     = {}
}

variable "allowed_models" {
  description = "Allowed Azure OpenAI models per environment instance."
  type = object({
    dev            = list(string)
    qa_primary     = list(string)
    qa_secondary   = list(string)
    prod_primary   = list(string)
    prod_secondary = list(string)
  })
  default = {
    dev            = ["gpt-4o-mini", "text-embedding-3-small"]
    qa_primary     = ["gpt-4o-mini", "text-embedding-3-small"]
    qa_secondary   = ["gpt-4o-mini", "text-embedding-3-small"]
    prod_primary   = ["gpt-4o-mini", "text-embedding-3-small"]
    prod_secondary = ["gpt-4o-mini", "text-embedding-3-small"]
  }
}

variable "model_versions" {
  description = "Model version mapping for Azure OpenAI deployments."
  type        = map(string)
  default = {
    "gpt-4o-mini"            = "2024-07-18"
    "text-embedding-3-small" = "1"
  }
}

variable "log_analytics_retention_days" {
  description = "Retention (days) for Log Analytics workspaces."
  type        = number
  default     = 90
}

variable "log_analytics_workspace_sku" {
  description = "Log Analytics workspace SKU."
  type        = string
  default     = "PerGB2018"
}

variable "storage_account_sku" {
  description = "Storage account SKU for diagnostics."
  type        = string
  default     = "Standard_ZRS"
}

variable "use_managed_identity" {
  description = "Whether the Horizon runner authenticates with a managed identity."
  type        = bool
  default     = true
}

variable "openai_sku_name" {
  description = "Azure OpenAI cognitive account SKU."
  type        = string
  default     = "S0"
}

variable "enable_resource_locks" {
  description = "Whether to create CanNotDelete locks on critical resources."
  type        = bool
  default     = true
}

variable "enable_gateway_subnet" {
  description = "Create a GatewaySubnet in each VNet (set true only when the gateway lives in the spoke)."
  type        = bool
  default     = false
}

variable "enable_demo_mode" {
  description = "When true, dev environment can skip customer-managed keys for demo deployments."
  type        = bool
  default     = false
}

variable "enabled_environments" {
  description = "List of environment keys to deploy. Leave empty to deploy all (dev, qa_primary, qa_secondary, prod_primary, prod_secondary)."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for env in var.enabled_environments : contains(["dev", "qa_primary", "qa_secondary", "prod_primary", "prod_secondary"], lower(env))])
    error_message = "enabled_environments accepts dev, qa_primary, qa_secondary, prod_primary, and prod_secondary entries."
  }
}
