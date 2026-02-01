---
name: landing-zone-quickstart
description: 'Bundled templates and reference data for quickly bootstrapping new landing zone deployments. Includes tfvars templates, validation rules, and region configuration.'
---

# Landing Zone Quickstart

This skill provides templates and reference data for bootstrapping new Azure OpenAI Landing Zone deployments.

## When to Use

- Starting a new deployment from scratch
- Generating tfvars files for a new application
- Validating configuration against approved settings
- Understanding the deployment structure

## Bundled Resources

### Configuration Templates

#### tfvars Template (Dev)

```terraform
# {APP_NAME} - Development Environment
# Template version: 1.0
# Copy to: deployments/{app_name}/tfvars/dev.tfvars

# Required: Organization and application identifiers
customer    = "{CUSTOMER_CODE}"  # 3-6 lowercase chars
app_name    = "{APP_NAME}"       # 3-12 lowercase alphanumeric

# Region: Must be in approved list
dev_region = "eastus2"

# Environment scope
enabled_environments = ["dev"]

# Demo mode: true = skip CMK for faster setup (dev only)
enable_demo_mode = true

# Network: On-premises ranges that need access
onprem_ip_ranges = ["10.0.0.0/8"]

# AI Models: Select from available models
allowed_models = {
  dev = ["gpt-4o-mini", "text-embedding-3-small"]
}

# Model versions (stable defaults)
model_versions = {
  "gpt-4o-mini"            = "2024-07-18"
  "gpt-4o"                 = "2024-08-06"
  "text-embedding-3-small" = "1"
}

# Resource protection (disabled for dev)
enable_resource_locks = false

# Metadata
tags = {
  project     = "{APP_NAME}"
  environment = "development"
  managed_by  = "terraform"
}
```

#### tfvars Template (Production)

```terraform
# {APP_NAME} - Production Environment
# Template version: 1.0
# ⚠️ REVIEW ALL SETTINGS BEFORE DEPLOYMENT

customer    = "{CUSTOMER_CODE}"
app_name    = "{APP_NAME}"

# Multi-region HA configuration
prod_primary_region   = "eastus2"
prod_secondary_region = "westus2"

# Production environments only
enabled_environments = ["prod_primary", "prod_secondary"]

# Full security controls REQUIRED
enable_demo_mode = false

# Network: Verify with network team before deployment
onprem_ip_ranges = ["10.0.0.0/8"]

# AI Models: Minimize to required models
allowed_models = {
  prod_primary   = ["gpt-4o-mini", "text-embedding-3-small"]
  prod_secondary = ["gpt-4o-mini", "text-embedding-3-small"]
}

# Resource locks REQUIRED
enable_resource_locks = true

# Extended retention for compliance
log_analytics_retention_days = 365

tags = {
  project     = "{APP_NAME}"
  environment = "production"
  managed_by  = "terraform"
  compliance  = "regulated"
}
```

### Reference Data

#### Approved Azure Regions

```json
{
  "allowedRegions": ["eastus", "eastus2", "centralus", "westus", "westus2"],
  "recommended": {
    "primary": "eastus2",
    "secondary": "westus2"
  },
  "notes": "Only US regions approved. Update in coordination with governance."
}
```

#### Available AI Models

| Model | Type | Recommended For |
|-------|------|-----------------|
| `gpt-4o` | Chat | Production workloads, best quality |
| `gpt-4o-mini` | Chat | Cost-effective, good for dev/test |
| `gpt-4-turbo` | Chat | High throughput scenarios |
| `gpt-35-turbo` | Chat | Legacy, cost-sensitive workloads |
| `text-embedding-3-small` | Embedding | General purpose embeddings |
| `text-embedding-3-large` | Embedding | Higher quality, larger vectors |
| `text-embedding-ada-002` | Embedding | Legacy compatibility |

#### Model Versions (Stable)

```json
{
  "gpt-4o": "2024-08-06",
  "gpt-4o-mini": "2024-07-18",
  "gpt-4-turbo": "2024-04-09",
  "gpt-35-turbo": "0125",
  "text-embedding-3-small": "1",
  "text-embedding-3-large": "1",
  "text-embedding-ada-002": "2"
}
```

#### Default Network Configuration

| Environment | Address Space | PE Subnet | AI Subnet | Mgmt Subnet |
|-------------|---------------|-----------|-----------|-------------|
| dev | 10.120.0.0/16 | 10.120.1.0/27 | 10.120.2.0/24 | 10.120.3.0/27 |
| qa_primary | 10.121.0.0/16 | 10.121.1.0/27 | 10.121.2.0/24 | 10.121.3.0/27 |
| qa_secondary | 10.122.0.0/16 | 10.122.1.0/27 | 10.122.2.0/24 | 10.122.3.0/27 |
| prod_primary | 10.123.0.0/16 | 10.123.1.0/27 | 10.123.2.0/24 | 10.123.3.0/27 |
| prod_secondary | 10.124.0.0/16 | 10.124.1.0/27 | 10.124.2.0/24 | 10.124.3.0/27 |

### Validation Rules

#### Input Validation

```yaml
customer:
  pattern: "^[a-z]{3,6}$"
  error: "Customer code must be 3-6 lowercase letters"
  examples: ["contoso", "acme", "fabrik"]

app_name:
  pattern: "^[a-z][a-z0-9]{2,11}$"
  error: "App name must be 3-12 lowercase alphanumeric, starting with letter"
  examples: ["chatbot", "riskbot", "docai"]

region:
  allowed: ["eastus", "eastus2", "centralus", "westus", "westus2"]
  error: "Region not in approved list"

cidr:
  pattern: "^([0-9]{1,3}\\.){3}[0-9]{1,3}/[0-9]{1,2}$"
  error: "Invalid CIDR notation"
  examples: ["10.0.0.0/8", "192.168.0.0/16"]
```

#### Environment Security Matrix

| Setting | Dev | QA | Prod |
|---------|-----|-----|------|
| `enable_demo_mode` | Optional | ❌ false | ❌ false |
| `enable_resource_locks` | Optional | ✅ true | ✅ true |
| CMK Required | No (demo) | Yes | Yes |
| Private Endpoints | Yes | Yes | Yes |
| Log Retention | 90 days | 90 days | 365 days |

## Deployment Checklist

### Before First Deployment

- [ ] Verify Azure subscription access
- [ ] Confirm region approval
- [ ] Review network CIDR allocation with network team
- [ ] Determine AI models needed
- [ ] Identify on-premises IP ranges for access

### Configuration Generation

- [ ] Run `/getting-started` prompt
- [ ] Review generated tfvars
- [ ] Configure `.env` from template
- [ ] Run `/validate-configuration`

### Deployment

- [ ] Run `scripts/azd-plan.ps1`
- [ ] Review plan output for unexpected changes
- [ ] Run `scripts/azd-up.ps1`
- [ ] Verify deployment with `terraform state list`

### Post-Deployment

- [ ] Test private endpoint connectivity
- [ ] Validate AI model accessibility
- [ ] Document any customizations
- [ ] Update team on deployment status

## Common Commands

```powershell
# Create new deployment structure
scripts/New-AppDeployment.ps1 -AppName "myapp" -Environment "dev"

# Preview infrastructure changes
scripts/azd-plan.ps1 -AppName "myapp" -Environment "dev"

# Deploy infrastructure
scripts/azd-up.ps1 -AppName "myapp" -Environment "dev"

# Destroy infrastructure
scripts/azd-down.ps1 -AppName "myapp" -Environment "dev"

# Validate region dependencies
scripts/Test-RegionDependencies.ps1 -Region "eastus2"

# Format Terraform
terraform fmt -recursive terraform/

# Validate Terraform
terraform -chdir=terraform validate
```

## Troubleshooting

### Common Issues

| Issue | Cause | Resolution |
|-------|-------|------------|
| "Region not allowed" | Using unapproved region | Use region from approved list |
| "CMK required" | Demo mode off, no Key Vault | Enable demo mode for dev, or provision Key Vault |
| "CIDR overlap" | Network conflict | Coordinate with network team for unique ranges |
| "Model unavailable" | Region limitation | Choose different region or model |

### Getting Help

1. Review generated configuration in `deployments/{app}/`
2. Check validation output from `/validate-configuration`
3. Review Terraform plan output
4. Consult `docs/` for architecture details
