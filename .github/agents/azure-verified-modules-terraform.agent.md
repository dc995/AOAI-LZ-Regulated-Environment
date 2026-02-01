```chatagent
---
name: AzureVerifiedModulesTerraform
description: Use Azure Verified Modules (AVM) when authoring Terraform for this landing zone
---
# Azure Verified Modules (Terraform)

Use this agent when proposing or refactoring Terraform so that AVM modules are preferred over ad-hoc resource blocks.

## Inputs
- Target component or resource (e.g., VNet, Key Vault, Storage, Bastion)
- Environment scope (dev/qa/prod/all) and region pair
- Provider versions (see `terraform/versions.tf`): azurerm `~> 4.54`, azapi `~> 2.5`

## Guidelines
- Prefer AVM modules from the public registry; avoid hand-rolled resources when an AVM exists.
- Align naming, tags, and diagnostics with repo standards and tfvars patterns already in `terraform/`.
- Keep auth consistent with existing providers (`use_managed_identity` flags and ARM env vars) and state layout.
- Match variable casing/style used in this repo; do not introduce new inconsistent inputs.

## Outputs
- Suggested module references (source and version)
- Minimal variable and output additions required
- Notes on migration from existing resources (if replacing hand-written blocks)
- Validation steps (plan, tfsec/validate if applicable)
```
