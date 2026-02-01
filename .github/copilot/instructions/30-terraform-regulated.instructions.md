---
applyTo: '**/*.tf'
description: 'Regulated industry Terraform patterns for secure Azure AI landing zones'
---

# Regulated Industry Terraform Patterns

## Context

- **Project Type**: Azure AI Landing Zone for Regulated Industries
- **Compliance**: Zero Trust, Fail-Closed Design, CMK Encryption
- **Architecture**: Single Root Module / Private-Only Data Plane / Customer-Managed Keys
- **Execution**: On-Premises or Hybrid Connectivity

## Single Root Module Pattern

- **Use ONE Terraform root module** with all resources defined in a single directory
- **NO nested modules initially** - simplicity and deterministic ordering first
- **Explicit dependency chains** using `depends_on` for audit trail and compliance
- **Single `terraform apply`** execution for atomic deployments

**Rationale**: Compliance requires deterministic, auditable infrastructure deployment with clear dependency chains and zero external choreography.

## Execution Sequence (Deterministic Ordering)

Follow this exact provisioning order using explicit `depends_on`:

**Phase 1: Foundation**
1. Resource Group
2. Virtual Network + Subnets
3. Network Security Groups
4. Private DNS Zones
5. VNet Links (DNS zones → VNet)

**Phase 2: Key Vault (Private-Only)**
6. Key Vault (with `public_network_access_enabled = false`)
7. Key Vault Private Endpoint
8. Private DNS A Record for Key Vault

**Phase 3: Identity & CMK**
9. User-Assigned Managed Identity (UAMI) for storage CMK
10. Key Vault Key (CMK) - **depends on PE + DNS**
11. Role Assignment (UAMI → Key Vault Crypto User)

**Phase 4: Data-Plane Resources**
12. Storage Account (private, CMK, UAMI)
13. Storage Private Endpoints
14. Azure OpenAI Account (private, CMK, UAMI)
15. Azure OpenAI Private Endpoints
16. Model Deployments

**Phase 5: Monitoring & Locks**
17. Log Analytics Workspace
18. Diagnostic Settings
19. Resource Locks (if enabled)

## Security Requirements

### Zero Public Exposure
```hcl
resource "azurerm_key_vault" "main" {
  public_network_access_enabled = false
  network_acls {
    default_action = "Deny"
    bypass         = "AzureServices"
  }
}
```

### CMK at Creation
```hcl
resource "azurerm_storage_account" "main" {
  customer_managed_key {
    key_vault_key_id          = azurerm_key_vault_key.storage.id
    user_assigned_identity_id = azurerm_user_assigned_identity.storage.id
  }
}
```

### Explicit Dependencies
```hcl
resource "azurerm_key_vault_key" "storage" {
  depends_on = [
    azurerm_private_endpoint.keyvault,
    azurerm_private_dns_a_record.keyvault
  ]
}
```

## NSG Rules Pattern

```hcl
# Allow on-prem ranges to private endpoints
resource "azurerm_network_security_rule" "allow_onprem" {
  access                      = "Allow"
  direction                   = "Inbound"
  source_address_prefixes     = var.onprem_ip_ranges
  destination_port_ranges     = ["443"]
}

# Deny all other inbound
resource "azurerm_network_security_rule" "deny_all" {
  access    = "Deny"
  direction = "Inbound"
  priority  = 4096
}
```
