# AI Agent Instructions

This file provides instructions for AI coding assistants (GitHub Copilot, etc.) working with this repository.

## Quick Commands

Run these commands frequently during development:

```powershell
# Terraform validation
terraform fmt -recursive terraform/
terraform -chdir=terraform validate

# Plan a deployment
scripts/azd-plan.ps1 -AppName "myapp" -Environment "dev"

# Deploy (after reviewing plan)
scripts/azd-up.ps1 -AppName "myapp" -Environment "dev"

# Tear down
scripts/azd-down.ps1 -AppName "myapp" -Environment "dev"

# Validate region compliance
scripts/Test-RegionDependencies.ps1 -Region "eastus2"
```

## Repository Overview

This is an Azure OpenAI Landing Zone for regulated industries, implementing:
- Terraform-based infrastructure as code (azurerm ~> 4.54, azapi ~> 2.5)
- Private-only networking with CMK encryption
- Multi-environment deployment (dev/qa/prod)
- CI/CD pipelines for automated provisioning

## Available Agents

Use these specialized agents for specific tasks:

| Agent | Purpose | Invoke |
|-------|---------|--------|
| `@orchestrator` | Coordinate deployments, guide new users | New deployments, onboarding |
| `@terraform-agent` | Terraform code generation and module updates | HCL changes, module additions |
| `@docs-agent` | Documentation writing and updates | README, architecture docs |
| `@verification-agent` | Validate command outcomes | Post-deployment checks |
| `@terraform-compliance` | Security and compliance review | Pre-production review |

## Available Prompts

| Prompt | Purpose |
|--------|---------|
| `/getting-started` | Interactive onboarding for new deployments |
| `/configure-environment` | Generate tfvars from requirements |
| `/validate-configuration` | Pre-flight checks before deployment |
| `/verify-execution` | Quick verification after commands |

## Boundaries

### Always Do

- Validate regions against `config/allowed-regions.json`
- Run `terraform fmt` and `terraform validate` before commits
- Generate tfvars in `deployments/<app>/tfvars/` directory
- Use placeholders like `<YOUR_SUBSCRIPTION_ID>` in docs
- Include inline comments in generated configuration
- Capture plan output as evidence before apply

### Ask First

- Modifying existing tfvars (may overwrite customizations)
- Deploying to QA or production environments
- Changing network CIDR ranges
- Adding dependencies to `terraform/providers.tf`
- Modifying CI/CD pipeline configuration

### Never Do

- Commit subscription IDs, tenant IDs, or secrets
- Deploy to production without explicit user confirmation
- Remove security controls (CMK, private endpoints, NSGs)
- Edit `terraform/*.tf` without delegating to `@terraform-agent`
- Skip validation for regulated environment deployments
- Echo credentials or API keys to terminal

## Code Style Examples

### Terraform - Good

```terraform
# Good: Explicit naming, proper validation, documented
variable "customer" {
  description = "Organization code for resource naming."
  type        = string

  validation {
    condition     = can(regex("^[a-z]{3,6}$", var.customer))
    error_message = "Customer must be 3-6 lowercase letters."
  }
}

resource "azurerm_resource_group" "main" {
  name     = "rg-${var.customer}-${var.app_name}-${var.environment}"
  location = var.region
  tags     = local.common_tags
}
```

### Terraform - Bad

```terraform
# Bad: Hardcoded values, no validation, undocumented
variable "customer" {}

resource "azurerm_resource_group" "main" {
  name     = "my-rg"
  location = "eastus"
}
```

### PowerShell - Good

```powershell
# Good: Typed parameters, error handling, no secrets in output
param(
    [Parameter(Mandatory)]
    [ValidatePattern('^[a-z][a-z0-9]{2,11}$')]
    [string]$AppName,

    [ValidateSet('dev', 'qa', 'prod')]
    [string]$Environment = 'dev'
)

$ErrorActionPreference = 'Stop'

try {
    Write-Host "Deploying $AppName to $Environment..."
    # deployment logic
}
catch {
    Write-Error "Deployment failed: $_"
    exit 1
}
```

### PowerShell - Bad

```powershell
# Bad: No types, echoes secrets, no error handling
param($app, $env)
Write-Host "Key is: $env:API_KEY"
terraform apply
```

## File Structure

```
terraform/              # Infrastructure as Code
  main.tf               # Root module composition
  variables.tf          # Input variables with validation
  locals.tf             # Naming conventions and computed values
  envs/                 # Shared environment defaults
scripts/                # PowerShell wrappers
  azd-plan.ps1          # Preview infrastructure changes
  azd-up.ps1            # Deploy infrastructure
  azd-down.ps1          # Destroy infrastructure
deployments/            # Per-app configuration (generated)
  <app>/tfvars/         # App-specific tfvars
config/                 # Shared configuration
  allowed-regions.json
docs/                   # Documentation
Pipelines/Jenkins/      # CI/CD samples
.github/
  agents/               # Specialized AI agents
  prompts/              # Workflow prompts
  skills/               # Procedural knowledge
  instructions/         # File-pattern rules
```

## Configuration Reference

### Approved Regions

```json
["eastus", "eastus2", "centralus", "westus", "westus2"]
```

### Available AI Models

- **Chat:** `gpt-4o`, `gpt-4o-mini`, `gpt-4-turbo`, `gpt-35-turbo`
- **Embedding:** `text-embedding-3-small`, `text-embedding-3-large`, `text-embedding-ada-002`

### Environment Security Matrix

| Setting | Dev | QA | Prod |
|---------|-----|-----|------|
| Demo mode | Optional | No | No |
| Resource locks | Optional | Yes | Yes |
| CMK required | No (demo) | Yes | Yes |

## Common Tasks

### Starting a New Deployment

Use the orchestrator: `@orchestrator` or run `/getting-started`

### Adding a New Environment

1. Update `terraform/variables.tf` with new region variables
2. Add environment block in `terraform/locals.tf`
3. Create tfvars in `deployments/<app>/tfvars/`
4. Run `/validate-configuration`

### Modifying Network Configuration

1. Coordinate CIDR ranges with network team
2. Update `onprem_ip_ranges` in tfvars
3. Run `terraform plan` to preview changes
4. Test private endpoint connectivity after apply

### Adding a New AI Model

1. Verify model availability in target region
2. Add to `allowed_models` in tfvars
3. Set version in `model_versions`
4. Run plan and validate deployment

## Git Workflow

- Default branch: `main`
- Feature branches: `feature/<task-id>-<slug>`
- Require PR for all changes
- Include plan output in PR description
