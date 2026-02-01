# Build & Run Guide

Use this guide to generate a Terraform plan and deploy the Azure OpenAI landing zone. All commands assume PowerShell.

## Prerequisites

- Azure CLI logged in to the target subscription and tenant (do not hard-code IDs in docs)
- Terraform CLI >= 1.10.0 available on PATH
- PowerShell 7+
- Network access from the runner to Azure endpoints

## Generate a Dev Plan (Recommended for Local Development)

```powershell
pwsh -NoProfile -File .\scripts\run-terraform-dev.sample.ps1
```

What it does:
- Forces CLI auth (`use_managed_identity=false`) to avoid metadata/IMDS failures on local machines
- Sets `TF_VAR_enabled_environments=["dev"]`, `TF_VAR_enable_demo_mode=true`
- Sets base identifiers (`app_name`, `customer`) from your configuration
- Runs `terraform plan -out tfplan-dev` from `terraform/`

## Manual Terraform Workflow

### Initialize

```powershell
# One-time init (local backend example)
terraform -chdir=terraform init -backend-config="path=.terraform-state/dev.tfstate"
```

### Validate

```powershell
terraform -chdir=terraform validate
```

### Plan

```powershell
# Plan with specific tfvars
terraform -chdir=terraform plan -var-file=envs/dev.tfvars -out=tfplan-dev
```

### Apply

```powershell
# Apply after review
terraform -chdir=terraform apply tfplan-dev
```

## Environment Scope Control

To limit which environments are provisioned, set `enabled_environments`:

```hcl
# In tfvars or via TF_VAR_enabled_environments
enabled_environments = ["dev"]  # Only deploy dev
enabled_environments = ["qa_primary", "qa_secondary"]  # Only QA pair
enabled_environments = []  # Deploy all (default)
```

## Demo Mode (Dev Only)

For development without CMK setup, enable demo mode:

```hcl
enable_demo_mode = true  # Skips CMK for dev environment only
```

## State Management

### Prevent Unintended Deletes

If state tracks resources you don't want Terraform to manage/delete, remove them:

```powershell
cd terraform
terraform state rm 'azurerm_resource_group.prod_secondary[0]'
terraform state rm 'azurerm_virtual_network.prod_secondary[0]'
# ... other resources as needed
```

Re-run plan after removing entries to verify expected changes.

## Updating Helper Scripts

If backend paths, subscription IDs, or tfvars defaults change:
1. Update `scripts/run-terraform-dev.sample.ps1`
2. Regenerate your local runtime script
3. Refresh snippets in this file and `README.md`

## Troubleshooting

### MSI/Metadata Errors
If plans fail with managed identity or IMDS errors on local machines:
1. Log in with Azure CLI: `az login`
2. Regenerate runtime script with `-UseManagedIdentity:$false`
3. Ensure `ARM_SUBSCRIPTION_ID` and `ARM_TENANT_ID` are set

### State Conflicts
If state shows resources you didn't expect:
1. Review current state: `terraform state list`
2. Remove unmanaged resources: `terraform state rm <address>`
3. Re-run plan to verify

### Network Connectivity
All data-plane endpoints are private. Ensure:
- VPN/ExpressRoute connectivity to Azure VNets
- DNS resolution for private endpoints
- NSG rules allow your IP ranges

## CI/CD Integration

For automated deployments, see:
- [Pipelines/Jenkins/README.md](Pipelines/Jenkins/README.md) - Jenkins pipeline setup
- [docs/azd-playbook.md](docs/azd-playbook.md) - Azure Developer CLI workflows
