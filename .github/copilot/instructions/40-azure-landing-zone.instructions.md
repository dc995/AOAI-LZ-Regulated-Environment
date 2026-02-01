---
applyTo: '**/*.tf'
description: 'Azure landing zone architecture with hybrid connectivity and on-premises execution'
---

# Azure Landing Zone Architecture

## Context

- **Project Type**: Azure AI Landing Zone (Spoke VNet Architecture)
- **Connectivity**: Hybrid Cloud (On-Premises ↔ Azure via VPN/ExpressRoute)
- **Architecture**: Hub-Spoke / Private Endpoints / Zero Public Exposure
- **DNS**: Split-brain DNS with conditional forwarders to Azure Private DNS

## Spoke VNet Pattern

```
┌─────────────────────────────────────────────────────────────┐
│ On-Premises Network                                         │
│ ┌─────────────────┐                                        │
│ │ DevOps Runner   │────────▶ Azure ARM API (Control Plane) │
│ │ (Terraform)     │                                        │
│ └─────────────────┘                                        │
│         │                                                   │
│         ▼ (VPN/ExpressRoute - Data Plane)                  │
└─────────┼───────────────────────────────────────────────────┘
          │
┌─────────▼─────────────────────────────────────────────────┐
│ Azure - Spoke VNet (10.100.0.0/16)                        │
│                                                            │
│ ┌────────────────────────────────────────────────┐       │
│ │ snet-privateendpoints (10.100.1.0/27)         │       │
│ │   ├─ Key Vault PE                             │       │
│ │   ├─ Storage PE                               │       │
│ │   └─ Azure OpenAI PE                          │       │
│ └────────────────────────────────────────────────┘       │
│                                                            │
│ ┌────────────────────────────────────────────────┐       │
│ │ Azure Private DNS Zones                        │       │
│ │   ├─ privatelink.vaultcore.azure.net          │       │
│ │   ├─ privatelink.blob.core.windows.net        │       │
│ │   └─ privatelink.openai.azure.com             │       │
│ └────────────────────────────────────────────────┘       │
│                                                            │
│ ┌────────────────────────────────────────────────┐       │
│ │ PaaS Resources (Private-Only)                  │       │
│ │   ├─ Key Vault (Premium/HSM)                   │       │
│ │   ├─ Storage Account (ZRS + CMK)               │       │
│ │   └─ Azure OpenAI (S0 + CMK)                   │       │
│ └────────────────────────────────────────────────┘       │
└────────────────────────────────────────────────────────────┘
```

## Subnet Structure

| Subnet | CIDR | Purpose |
|--------|------|---------|
| snet-privateendpoints | /27 | Host private endpoints, allow on-prem inbound |
| snet-ai-services | /24 | Reserved for compute, default deny NSG |
| snet-management | /27 | Management/bastion workloads, tightly scoped NSG |
| GatewaySubnet | /27 | Required if VPN gateway resides in this VNet |

## Network Security Groups

- Allow on-prem IP ranges inbound on 443 for private endpoint subnet
- Deny all other inbound traffic
- Enable NSG Flow Logs with 90-day retention via Log Analytics

## Private DNS Zones

Create and link these zones:

| Zone | Services |
|------|----------|
| `privatelink.vaultcore.azure.net` | Key Vault |
| `privatelink.blob.core.windows.net` | Storage Blob |
| `privatelink.file.core.windows.net` | Storage File |
| `privatelink.queue.core.windows.net` | Storage Queue |
| `privatelink.table.core.windows.net` | Storage Table |
| `privatelink.openai.azure.com` | Azure OpenAI |
| `privatelink.cognitiveservices.azure.com` | Cognitive Services |

## On-Premises DNS Integration

Configure on-premises DNS servers with conditional forwarders:
- Forward `*.privatelink.*.azure.net` queries to Azure DNS (168.63.129.16 via VPN/ER)
- Ensure DNS resolution works before deploying private endpoints
