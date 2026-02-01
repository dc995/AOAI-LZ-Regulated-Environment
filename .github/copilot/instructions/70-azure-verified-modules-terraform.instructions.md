---
applyTo: '**/*.tf'
description: 'Use Azure Verified Modules (AVM) before hand-rolling Terraform resources'
---

# Azure Verified Modules (Terraform)

- Prefer Azure Verified Modules (AVM) when an AVM exists for the target service instead of bespoke resources.
- Keep provider versions aligned with repo standards (azurerm `~> 4.54`, azapi `~> 2.5`) and the backend/state layout already defined.
- Follow existing variable naming and tagging patterns; avoid introducing divergent input shapes.
- Preserve authentication patterns used in this repo (ARM environment variables, `use_managed_identity` flags where applicable).
- When proposing code, include the module source, version, required variables, and any outputs to thread into current modules.
- If replacing hand-written resources, describe migration steps and validation (plan/apply scope, state moves if needed).

## When to Use AVM

| Resource Type | AVM Module | Notes |
|---------------|------------|-------|
| Virtual Network | `Azure/avm-res-network-virtualnetwork/azurerm` | Includes subnets, NSGs |
| Key Vault | `Azure/avm-res-keyvault-vault/azurerm` | Premium SKU, HSM support |
| Storage Account | `Azure/avm-res-storage-storageaccount/azurerm` | CMK, private endpoints |
| Log Analytics | `Azure/avm-res-operationalinsights-workspace/azurerm` | Diagnostic destinations |

## AVM Integration Pattern

```hcl
module "keyvault" {
  source  = "Azure/avm-res-keyvault-vault/azurerm"
  version = "~> 0.5"

  name                = local.keyvault_name
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  tenant_id           = data.azurerm_client_config.current.tenant_id
  
  sku_name                        = "premium"
  public_network_access_enabled   = false
  purge_protection_enabled        = true
  soft_delete_retention_days      = 90
  
  tags = local.common_tags
}
```

## Reference

- [Azure Verified Modules Registry](https://registry.terraform.io/namespaces/Azure)
- [AVM Terraform Guidelines](https://azure.github.io/Azure-Verified-Modules/)
