# Sample Application - Dev Environment
# Copy and customize for your deployment

customer    = "contoso"
app_name    = "sampleapp"

# Region configuration
dev_region = "eastus2"

# Limit to dev environment only
enabled_environments = ["dev"]

# Demo mode skips CMK setup for faster iteration
enable_demo_mode = true

# Network access - replace with your network ranges
onprem_ip_ranges = ["10.0.0.0/8"]

# Models to deploy
allowed_models = {
  dev = ["gpt-4o", "text-embedding-ada-002"]
}

# Model versions (optional - defaults used if not specified)
model_versions = {
  "gpt-4o"                  = "2024-08-06"
  "text-embedding-ada-002"  = "2"
}

# Resource locks (disabled for dev)
enable_resource_locks = false

# Additional tags
tags = {
  project     = "sample-app"
  environment = "development"
}
