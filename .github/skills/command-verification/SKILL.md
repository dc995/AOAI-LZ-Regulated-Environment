---
name: 'command-verification'
description: 'Detailed verification procedures and checklists for validating command execution results. Provides structured approaches for verifying Git, Terraform, Azure, and script operations.'
---

# Command Verification Skill

This skill provides comprehensive verification procedures for validating that executed commands and operations achieved their intended outcomes.

## When to Use This Skill

- After executing any command that modifies state
- When validating infrastructure deployments
- Before marking tasks as complete
- When troubleshooting failed operations
- As part of PR review workflows

## Verification Categories

### 1. Git Verification

Verify Git operations completed correctly:

```powershell
# Check current branch
git branch --show-current

# Verify last commit
git log -1 --oneline

# Show changed files in last commit
git show --stat HEAD

# Check for uncommitted changes
git status --short

# Verify remote tracking
git branch -vv
```

**Checklist:**
- [ ] Correct branch is checked out
- [ ] Commit message matches intent
- [ ] Expected files are in the commit
- [ ] No unintended files modified
- [ ] Branch is tracking correct remote

### 2. Terraform Verification

Verify Terraform operations:

```powershell
# Format check
terraform fmt -check -recursive

# Validate configuration
terraform validate

# Show current state
terraform state list

# Show specific resource
terraform state show <resource_address>

# Compare plan to actual
terraform plan -detailed-exitcode
```

**Checklist:**
- [ ] `terraform fmt` passes (exit code 0)
- [ ] `terraform validate` passes
- [ ] Expected resources in state
- [ ] Resource attributes match tfvars
- [ ] No drift from plan

### 3. Azure Resource Verification

Verify Azure resources exist and are configured correctly:

```powershell
# Check resource exists
az resource show --ids <resource_id>

# List resources in RG
az resource list -g <rg-name> -o table

# Check specific resource types
az keyvault show -n <name>
az storage account show -n <name>
az cognitiveservices account show -n <name> -g <rg>

# Verify private endpoints
az network private-endpoint list -g <rg> -o table

# Check diagnostic settings
az monitor diagnostic-settings list --resource <resource_id>
```

**Checklist:**
- [ ] Resource exists in correct subscription
- [ ] Resource is in correct resource group
- [ ] SKU/tier matches specification
- [ ] Network configuration correct (private endpoints, NSGs)
- [ ] Encryption configured (CMK if required)
- [ ] Diagnostic settings enabled
- [ ] Tags applied correctly

### 4. Script Execution Verification

Verify PowerShell/bash script results:

```powershell
# Check last exit code
$LASTEXITCODE

# Verify file creation
Test-Path <expected_file>

# Check file content
Get-Content <file> | Select-Object -First 10

# Verify environment variables
$env:VARIABLE_NAME
```

**Checklist:**
- [ ] Exit code is 0
- [ ] Expected output produced
- [ ] Files created/modified as expected
- [ ] No error messages in output
- [ ] Side effects occurred correctly

### 5. File Content Verification

Verify file content matches requirements:

```powershell
# Check YAML syntax
python -c "import yaml; yaml.safe_load(open('<file>'))"

# Check JSON syntax
python -c "import json; json.load(open('<file>'))"

# Validate Terraform
terraform fmt -check <file>
terraform validate

# Check markdown links (basic)
Select-String -Path <file> -Pattern '\[.*\]\(.*\)'
```

**Checklist:**
- [ ] File exists at expected path
- [ ] Syntax is valid (YAML, JSON, HCL, etc.)
- [ ] Required sections present
- [ ] No placeholder values remaining
- [ ] Formatting matches project standards

## Verification Report Template

Use this template for reporting verification results:

```markdown
## Verification Report

**Operation**: [What was executed]
**Timestamp**: [When verification ran]
**Status**: ✅ PASSED | ⚠️ PARTIAL | ❌ FAILED

### Summary
[Brief description of what was verified]

### Checks Performed

| Category | Check | Status | Evidence |
|----------|-------|--------|----------|
| Git | Branch correct | ✅ | `staging` |
| Git | Files committed | ✅ | 3 files |
| Terraform | Format | ✅ | Exit code 0 |
| Terraform | Validate | ✅ | Success |
| Azure | Resource exists | ❌ | Not found |

### Discrepancies

[List any differences between expected and actual outcomes]

### Evidence

[Include relevant command output, screenshots, or logs]

### Remediation Steps

[If verification failed, list steps to fix]

### Next Steps

[Recommended follow-up actions]
```

## Integration with Workflow

1. **Pre-commit**: Run format and validation checks
2. **Post-command**: Verify expected outcomes
3. **PR Review**: Validate all acceptance criteria
4. **Deployment**: Confirm resources provisioned correctly
5. **Rollback**: Verify state restored if needed

## Common Failure Patterns

| Symptom | Likely Cause | Verification |
|---------|--------------|--------------|
| File not found | Wrong path or not created | `Test-Path` |
| Terraform drift | Manual changes in Azure | `terraform plan` |
| Permission denied | Missing RBAC | `az role assignment list` |
| Resource not ready | Async provisioning | Poll resource state |
| Config mismatch | Wrong tfvars or params | Compare state to spec |
