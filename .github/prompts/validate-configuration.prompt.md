---
agent: 'agent'
description: 'Pre-flight validation checks before deploying a landing zone configuration'
tools:
  - terminalLastCommand
  - changes
  - problems
  - run
  - runCommand
---

# Validate Configuration

Run comprehensive pre-flight checks before deploying a landing zone.

## When to Use

- After generating configuration with `/configure-environment`
- Before running `azd-plan.ps1` or `azd-up.ps1`
- When troubleshooting deployment failures
- After modifying existing tfvars

## Required Inputs

```
App Name: {app_name}
Environment: dev | qa | prod
```

## Validation Checklist

### 1. File Existence Checks

Verify required files exist:

```powershell
# Check tfvars exists
Test-Path "deployments/{app_name}/tfvars/{env}.tfvars"

# Check core terraform files
Test-Path "terraform/main.tf"
Test-Path "terraform/variables.tf"
Test-Path "terraform/providers.tf"
```

**Expected:** All files exist
**If missing:** Report which files are missing and suggest remediation

### 2. Region Compliance

Read `config/allowed-regions.json` and verify all regions in tfvars are allowed:

```powershell
$allowedRegions = (Get-Content config/allowed-regions.json | ConvertFrom-Json).allowedRegions
$tfvars = Get-Content "deployments/{app_name}/tfvars/{env}.tfvars" -Raw

# Extract regions from tfvars
# Verify each is in $allowedRegions
```

**Expected:** All regions in approved list
**If violation:** Report unapproved region and list valid alternatives

### 3. Terraform Syntax Validation

```powershell
# Format check
terraform fmt -check -recursive terraform/

# Validate configuration
terraform -chdir=terraform init -backend=false
terraform -chdir=terraform validate
```

**Expected:** Exit code 0, no errors
**If errors:** Report validation errors with file/line references

### 4. Variable Completeness

Parse tfvars and verify required variables:

| Variable | Required | Validation |
|----------|----------|------------|
| `customer` | ✅ | 3-6 lowercase chars |
| `app_name` | ✅ | 3-12 lowercase alphanumeric |
| `dev_region` | ✅ (dev) | Valid Azure region |
| `enabled_environments` | ✅ | Non-empty list |
| `allowed_models` | ✅ | At least one model per enabled env |
| `onprem_ip_ranges` | ✅ | Valid CIDR list |

**Expected:** All required variables present and valid
**If missing:** List missing variables with expected format

### 5. Network CIDR Validation

Check for CIDR issues:

```powershell
# Validate CIDR syntax
# Check for overlaps between environments
# Verify subnet fits within address space
```

**Common issues:**
- Invalid CIDR notation (e.g., `10.0.0.0/33`)
- Subnet larger than address space
- Overlapping ranges between environments

### 6. Model Availability Check

Verify requested models are available in selected regions:

```powershell
# Azure OpenAI model availability varies by region
# Common models available in US regions:
# - gpt-4o, gpt-4o-mini: eastus, eastus2, westus, westus2
# - text-embedding-3-*: eastus, eastus2, westus, westus2
```

**Expected:** All models available in target regions
**If unavailable:** Suggest alternative regions or models

### 7. Security Configuration Check

For non-demo deployments:

```powershell
# Verify CMK requirements if enable_demo_mode = false
# Check resource locks for prod
# Validate private endpoint configuration
```

| Environment | Demo Mode | Resource Locks |
|-------------|-----------|----------------|
| dev | Optional | Optional |
| qa | ❌ Not allowed | ✅ Required |
| prod | ❌ Not allowed | ✅ Required |

### 8. Environment Variables Check

Verify required env vars are documented:

```powershell
# Check .env.template exists
Test-Path "deployments/{app_name}/.env.template"

# Verify it contains required variables
$template = Get-Content "deployments/{app_name}/.env.template"
# Should contain: AZURE_SUBSCRIPTION_ID, AZURE_TENANT_ID, APP_NAME, ENVIRONMENT
```

## Output Format

### Success Report

```markdown
## ✅ Validation Passed

**Application:** {app_name}
**Environment:** {env}
**Timestamp:** {datetime}

### Checks Completed

| Check | Status | Details |
|-------|--------|---------|
| File existence | ✅ Pass | All required files present |
| Region compliance | ✅ Pass | Using eastus2 (approved) |
| Terraform syntax | ✅ Pass | Format and validation clean |
| Variable completeness | ✅ Pass | All required vars present |
| Network CIDR | ✅ Pass | No overlaps detected |
| Model availability | ✅ Pass | gpt-4o-mini available in eastus2 |
| Security config | ✅ Pass | Demo mode appropriate for dev |
| Environment vars | ✅ Pass | Template present |

### Ready to Deploy

```powershell
# Preview changes
scripts/azd-plan.ps1 -AppName "{app_name}" -Environment "{env}"

# Deploy after reviewing plan
scripts/azd-up.ps1 -AppName "{app_name}" -Environment "{env}"
```
```

### Failure Report

```markdown
## ❌ Validation Failed

**Application:** {app_name}
**Environment:** {env}
**Timestamp:** {datetime}

### Issues Found

| Check | Status | Issue |
|-------|--------|-------|
| Region compliance | ❌ Fail | `northeurope` not in approved list |
| Security config | ⚠️ Warn | Demo mode enabled for QA |

### Remediation Required

#### 1. Region Compliance (Blocking)

**Issue:** Region `northeurope` is not in the approved regions list.

**Approved regions:** eastus, eastus2, centralus, westus, westus2

**Fix:** Update `deployments/{app_name}/tfvars/{env}.tfvars`:
```terraform
dev_region = "eastus2"  # Changed from northeurope
```

#### 2. Security Configuration (Warning)

**Issue:** `enable_demo_mode = true` in QA environment.

**Risk:** QA should mirror production security controls.

**Fix:** Update tfvars:
```terraform
enable_demo_mode = false
```

### Re-validate After Fixes

After making corrections, run validation again:
```
/validate-configuration app_name={app_name} environment={env}
```
```

## Quick Validation Command

For users who want to run validation manually:

```powershell
# Quick validation script
$app = "{app_name}"
$env = "dev"

# 1. Check files exist
if (-not (Test-Path "deployments/$app/tfvars/$env.tfvars")) {
    Write-Error "tfvars not found"
    exit 1
}

# 2. Terraform validate
terraform -chdir=terraform fmt -check -recursive
terraform -chdir=terraform init -backend=false
terraform -chdir=terraform validate

# 3. Region check
$config = Get-Content config/allowed-regions.json | ConvertFrom-Json
Write-Host "Allowed regions: $($config.allowedRegions -join ', ')"
```

## Integration with Deployment

After successful validation:

1. Capture validation report as evidence
2. Proceed to `azd-plan.ps1`
3. Review plan output
4. Execute `azd-up.ps1` only after plan review
