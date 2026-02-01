---
applyTo: '**/*.tf'
description: 'Standard Terraform best practices for cloud infrastructure provisioning'
---

# Terraform Best Practices

## General Guidelines

- Use idiomatic Terraform syntax (`.tf` and `.tfvars` files)
- Follow HCL formatting using `terraform fmt`
- Always declare variable types and add descriptions
- Use `locals` for repeated values and naming conventions
- Use modules to encapsulate reusable infrastructure components
- Keep each resource file small and single-purpose
- Prefer resource-specific files (e.g., `network.tf`, `compute.tf`, `storage.tf`) for clarity
- Use semantic versioning for modules
- Document all modules with `README.md`, `variables.tf`, and `outputs.tf`

## File Structure

```text
terraform/
  main.tf                   # Primary resource definitions
  variables.tf              # Input variables with types and descriptions
  locals.tf                 # Local values, naming conventions
  outputs.tf                # Output values
  providers.tf              # Provider configurations
  backend.tf                # Remote state backend configuration
  versions.tf               # Terraform and provider version constraints
  
  network.tf                # Network resources (VNet, subnets, NSGs)
  identity.tf               # Identity resources (managed identities)
  keyvault.tf               # Key Vault resources
  storage.tf                # Storage resources
  openai.tf                 # Azure OpenAI resources
  monitoring.tf             # Monitoring and diagnostics
  locks.tf                  # Resource locks
  
  envs/                     # Environment-specific tfvars
    dev.tfvars
    qa.tfvars
    prod.tfvars
```

## Patterns to Follow

**Variable Definitions:**
```hcl
variable "location" {
  description = "Azure region for resource deployment"
  type        = string
  default     = "eastus2"
  
  validation {
    condition     = contains(["eastus2", "westus2", "centralus"], var.location)
    error_message = "Location must be one of: eastus2, westus2, centralus."
  }
}
```

**Local Values:**
```hcl
locals {
  prefix      = "${var.customer}-${var.app_name}"
  common_tags = {
    managed_by  = "terraform"
    environment = var.environment
  }
}
```

**Resource Naming:**
```hcl
resource "azurerm_resource_group" "main" {
  name     = "${local.prefix}-rg-${var.environment}"
  location = var.location
  tags     = local.common_tags
}
```

## Anti-Patterns to Avoid

- Hard-coded values instead of variables
- Missing variable descriptions or types
- Overly complex expressions without locals
- Secrets in tfvars files (use Key Vault references)
- Missing provider version constraints
