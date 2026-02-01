# Terraform Architecture and Operating Guide

Audience: new engineers owning the Azure AI landing zone Terraform in `terraform/`.

## What This Stack Builds
- Five isolated spokes: dev, QA (primary/secondary), prod (primary/secondary) with identical topology.
- Private-only data plane for Key Vault, Storage, and Azure OpenAI; customer-managed keys (CMK) everywhere except optional dev demo mode.
- Per-environment Log Analytics + diagnostics, optional CanNotDelete locks, and private DNS zones for vault/storage/openai/cognitive.

## Repo Layout (authoritative)
- `terraform/backend.tf` – local backend only (path supplied at `init`).
- `terraform/versions.tf` – Terraform >= 1.10.0, providers `azurerm ~> 4.54`, `azapi ~> 2.5`.
- `terraform/providers.tf` – azurerm/azapi configured for MSI (`use_managed_identity`) or CLI creds.
- `terraform/variables.tf` – inputs: customer/app, regions, network CIDRs, allowed models, toggles (locks, demo mode, enabled_environments, gateway subnet, CMK), auth mode, SKU choices.
- `terraform/locals.tf` – naming, per-environment metadata (RG/VNet/subnet/PE names, LA workspace, watcher), tags, DNS zone lists, CMK-on/off per env.
- `terraform/network.tf` – RGs, VNets, three subnets per env (PE/AI/management), NSGs (allow on-prem CIDRs to PE, deny-all fallback), NSG associations.
- `terraform/dns.tf` – private DNS zones (`vaultcore`, `blob/file/queue/table`, `openai`, `cognitiveservices`) + VNet links per env.
- `terraform/identity.tf` – UAMIs per env for storage and OpenAI.
- `terraform/keyvault.tf` – premium, private-only KV per env + private endpoints.
- `terraform/keys.tf` – CMKs (RSA-3072) and Crypto Service role assignments to storage/OpenAI UAMIs; dev can skip CMK when `enable_demo_mode=true`.
- `terraform/storage.tf` – ZRS storage accounts, private endpoints, CMK wiring (dev uses azapi to avoid shared-key paths), network rules deny-all except PE subnet.
- `terraform/openai.tf` – Azure OpenAI accounts (private, UAMI, CMK), private endpoints, model deployments driven by `allowed_models`/`model_versions` per env.
- `terraform/monitoring.tf` – Log Analytics per env; diagnostic settings on KV/Storage/OpenAI (logs + metrics; storage metrics only Transaction/Capacity); Network Watcher per region.
- `terraform/locks.tf` – optional CanNotDelete locks on KV, storage, and VNet when `enable_resource_locks=true`.
- `terraform/envs/*.tfvars` – placeholder tfvars examples per lifecycle (dev/qa/prod). Prefer placing real bundles under `customers/<customer>/<env>.tfvars`.
- `terraform/customers/` – reserved for customer-specific tfvars bundles (keeps root code immutable).
- `terraform/provider.conf.json` – provider override file (if needed for proxy/cert); optional.
- `scripts/run-terraform-dev.sample.ps1` – template helper to run a dev-only plan with demo mode and MSI disabled. Copy it to an ignored local script (for example under `temp/`) if you want a personalized helper.

## Inputs and Toggles (quick reference)
- Identity: `use_managed_identity` (default true). Set false when using Azure CLI creds; keep `ARM_SUBSCRIPTION_ID/TENANT_ID` set.
- Scope control: `enabled_environments` list gates which env blocks render (dev/qa_primary/qa_secondary/prod_primary/prod_secondary).
- Regions/CIDRs: `dev_region`, `qa_*`, `prod_*`; `network_configuration` map holds VNet/subnet CIDRs per env.
- Access: `onprem_ip_ranges` feeds NSG allow rules to the PE subnets.
- Models: `allowed_models` (per env) + `model_versions` drive `azurerm_cognitive_deployment` resources.
- Security: `enable_demo_mode` skips CMK for dev only; `enable_resource_locks` enables CanNotDelete locks; `enable_gateway_subnet` creates `GatewaySubnet` in each VNet when true.
- SKUs: `openai_sku_name` (default S0), `storage_account_sku` (default Standard_ZRS), `log_analytics_*` retention/SKU.

## Naming and Tagging
- Prefix = `<customer>-<app>`; compact prefix trims to 16 chars for length-constrained resources (storage/KV).
- Tag set = `managed_by=terraform`, `landingzone=azure-openai`, workload/customer/project plus per-env `environment/role/region` tags; merge in `var.tags`.

## Resource Flow and Dependencies
1) Resource groups → VNets/subnets/NSGs → private DNS zones/links.
2) UAMIs → Key Vaults (private) → CMKs → role assignments to UAMIs.
3) Storage accounts (deny public, OAuth-only, CMK; dev via azapi) + private endpoints + DNS zone groups.
4) Azure OpenAI accounts (private, UAMI, CMK) + private endpoints + DNS zone groups + deployments per model.
5) Log Analytics → diagnostic settings (KV logs + metrics, storage metrics only, OpenAI logs/metrics) → optional locks.
6) Network Watchers provisioned one per unique region across enabled envs.

## How to Supply Configuration
- Create tfvars per workload under `customers/<customer>/<env>.tfvars` (or reuse `envs/*.tfvars` placeholders).
- Minimum entries: `customer`, `app_name`, region overrides (if any), `onprem_ip_ranges`, `allowed_models`, optional tag map and custom network CIDRs.
- To limit scope: set `enabled_environments = ["dev"]` (or another subset) when planning/applying.
- For demo/dev without CMK: set `enable_demo_mode = true` (affects dev only).

## Running Terraform (PowerShell examples)
```powershell
# One-time init with local state path
terraform -chdir=terraform init -backend-config="path=$(Resolve-Path ./.terraform-state/dev.tfstate)"

# Validate
terraform -chdir=terraform validate

# Plan for a specific tfvars
terraform -chdir=terraform plan -var-file=customers/<customer>/dev.tfvars -out=tfplan-dev

# Apply after approval
terraform -chdir=terraform apply tfplan-dev
```

Helper (dev-only, demo mode, no MSI): `pwsh -File scripts/run-terraform-dev.sample.ps1` (expects ARM_* env vars set; writes `tfplan-dev`).

## Operations Notes
- All data-plane endpoints are private; NSGs allow only `onprem_ip_ranges` to 443 on PE subnets and deny everything else.
- CMK: RSA-3072 keys in KV; storage/OpenAI UAMIs get `Key Vault Crypto Service Encryption User` role. Dev CMK is optional via `enable_demo_mode`.
- Diagnostics: storage limited to metrics categories (Transaction, Capacity); KV and OpenAI send logs + AllMetrics; Log Analytics retention defaults to 90 days.
- Locks: toggled via `enable_resource_locks`; applied after diagnostics and PEs exist.
- Gateway subnet: off by default; turn on only when the VNet hosts VPN/ER gateway.

## CMK Wiring (Key → Identity → Resource)

Authoritative sources:
- Identities: [`terraform/identity.tf`](../terraform/identity.tf)
- Key Vault + private endpoint: [`terraform/keyvault.tf`](../terraform/keyvault.tf)
- CMK keys + role assignments: [`terraform/keys.tf`](../terraform/keys.tf)
- Storage CMK attachment: [`terraform/storage.tf`](../terraform/storage.tf)
- Azure OpenAI CMK attachment: [`terraform/openai.tf`](../terraform/openai.tf)

### Mapping Table

| Environment | Key Vault key | Storage identity → resource | OpenAI identity → resource |
| --- | --- | --- | --- |
| Dev | `azurerm_key_vault_key.dev` (only when `local.cmk_required.dev`) | `azurerm_user_assigned_identity.dev_storage` → `azapi_resource.dev_storage` *(encryption keySource is `Microsoft.Storage`, not Key Vault CMK)* | `azurerm_user_assigned_identity.dev_openai` → `azurerm_cognitive_account.dev` *(CMK block is conditional)* |
| QA Primary | `azurerm_key_vault_key.qa_primary` | `azurerm_user_assigned_identity.qa_primary_storage` → `azurerm_storage_account.qa_primary` *(CMK via `customer_managed_key.user_assigned_identity_id`)* | `azurerm_user_assigned_identity.qa_primary_openai` → `azurerm_cognitive_account.qa_primary` *(CMK via `customer_managed_key.identity_client_id`)* |
| QA Secondary | `azurerm_key_vault_key.qa_secondary` | `azurerm_user_assigned_identity.qa_secondary_storage` → `azurerm_storage_account.qa_secondary` | `azurerm_user_assigned_identity.qa_secondary_openai` → `azurerm_cognitive_account.qa_secondary` |
| Prod Primary | `azurerm_key_vault_key.prod_primary` | `azurerm_user_assigned_identity.prod_primary_storage` → `azurerm_storage_account.prod_primary` | `azurerm_user_assigned_identity.prod_primary_openai` → `azurerm_cognitive_account.prod_primary` |
| Prod Secondary | `azurerm_key_vault_key.prod_secondary` | `azurerm_user_assigned_identity.prod_secondary_storage` → `azurerm_storage_account.prod_secondary` | `azurerm_user_assigned_identity.prod_secondary_openai` → `azurerm_cognitive_account.prod_secondary` |

### Notes
- The role assignment that enables CMK usage is always `Key Vault Crypto Service Encryption User`, scoped to the specific Key Vault key and granted to the relevant UAMI principal IDs (see `terraform/keys.tf`).
- Dev demo mode: setting `enable_demo_mode=true` flips `local.cmk_required.dev` to false (see [`terraform/locals.tf`](../terraform/locals.tf)), which skips the dev CMK key and CMK attachments.

## What to Check in Plans
- Storage/KV/OpenAI `public_network_access_enabled = false` and CMK references present (except dev demo mode).
- Private endpoints created for KV/Storage/OpenAI and DNS zone groups attached to the right zones.
- NSGs attached to PE subnets and only allow listed `onprem_ip_ranges`.
- Correct env subset rendered based on `enabled_environments`.
- OpenAI deployments match `allowed_models` per env and use expected `model_versions`.

## Troubleshooting Pointers
- Provider auth failures: set `use_managed_identity=false` when running with Azure CLI creds; ensure ARM subscription/tenant env vars are present.
- Missing providers on validate: rerun `terraform init -upgrade` after cleaning `.terraform/`.
- Storage diagnostic category errors: only `Transaction` and `Capacity` are enabled (logs are intentionally omitted).
- Long resource names: storage/KV names are auto-trimmed via `compact_prefix`; prefer shorter `customer`/`app_name` if hitting limits.

## Hand-off Checklist
- Confirm tfvars exist for each managed workload under `customers/` (or override `envs/*.tfvars`).
- Document which environments should be active (`enabled_environments`) and whether dev demo mode is allowed.
- Capture current state paths/locations and who owns the state files.
- Keep `terraform/README.md` and this guide in sync when files/toggles change.
