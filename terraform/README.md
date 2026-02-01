# Azure AI Landing Zone (Terraform)

Terraform implementation of an enterprise-grade Azure AI landing zone that provisions isolated spokes for Dev, QA (primary/secondary), and Prod (primary/secondary). Every data-plane service (Key Vault, Storage, Azure OpenAI) is private-only, customer-managed-key (CMK) encrypted, and reachable from on-premises runners through hybrid connectivity.

## Architecture Highlights

- Single Terraform root module with deterministic ordering (resource groups → network → DNS → Key Vault → CMK → storage/OpenAI → monitoring hooks).
- Per-environment spoke VNets with dedicated subnets for private endpoints, future AI compute, and management tooling. Optional `GatewaySubnet` can be enabled when VPN/ExpressRoute terminates in the spoke.
- Network security groups (NSGs) implement fail-closed ACLs that only allow on-premises source CIDRs into the private endpoint subnet.
- Private DNS zones for vaultcore, blob/file/queue/table, and OpenAI/Cognitive Services are created in every environment, with split-brain DNS expectations for on-prem conditional forwarders.
- Premium Key Vault instances expose only private endpoints, enforce purge protection, and host CMKs that are consumed via user-assigned managed identities (UAMIs) to break cyclic dependencies.
- ZRS storage accounts and Azure OpenAI cognitive accounts enable CMK encryption at creation time, private endpoints, and diagnostics tags for compliance tracking.
- Application tfvars live under `deployments/<app>/tfvars/` and shared environment defaults live under `terraform/envs/`.

## Usage Modes

- **Terraform-only (primary, recommended for end customers):** Run Terraform CLI directly with Azure backend and env tfvars; ignore azd if you do not need it. Follow the standard flow: fmt → init (with backend-config) → validate → plan → apply.
- **Optional azd for developers:** azd can manage local env metadata under `.azure/` and call wrappers, but Terraform remains the source of truth. azd is not required for CI/CD or core consumption.

## Prerequisites

- Terraform CLI `>= 1.10.0` (pinned at 1.14.1) with access to the build runner.
- Azure CLI (or Managed Identity) authenticated with sufficient rights to create networking, Key Vault, storage, and Azure OpenAI resources in the target subscription.
- Remote Azure Storage backend per ADR-001 (one key per env/app). The current `backend.tf` is a local placeholder—configure the Azure backend before shared/team runs. Avoid `.terraform-state/` for collaborative work.
- Connectivity from the runner to Azure via your organization’s proxy plus VPN/ExpressRoute routing so private endpoints can be resolved and reached.
- DNS administrators ready to add conditional forwarders pointing `privatelink.*` zones to Azure (168.63.129.16) once the private DNS zones exist.

## Repository Layout

```text
terraform/
├── backend.tf               # Backend configuration (replace local placeholder with azure backend per ADR-001)
├── versions.tf              # Terraform and provider constraints (azurerm ~> 4.54, azapi ~> 2.5)
├── providers.tf             # azurerm + azapi providers with optional managed identity auth
├── variables.tf             # Inputs for customer codes, regions, networks, allowed models, etc.
├── locals.tf                # Naming standards, tag sets, DNS zone list, per-environment metadata
├── network.tf               # Resource groups, VNets, subnets, NSGs, and NSG associations
├── dns.tf                   # Private DNS zones and VNet links (vaultcore/blob/file/queue/table/openai/cognitive)
├── identity.tf              # UAMIs for storage and Azure OpenAI per environment
├── keyvault.tf              # Premium Key Vaults, private endpoints, and DNS zone groups
├── keys.tf                  # CMK definitions plus Crypto Service role assignments
├── storage.tf               # CMK-enabled Storage Accounts, private endpoints, and network rules
├── openai.tf                # Azure OpenAI accounts, private endpoints, and model deployments
├── customers/               # Legacy location for customer-specific tfvars bundles
└── environments/            # Legacy location for shared environment overrides
```

## Configuration Steps

1. **Decide on naming inputs** – Set `customer` (3–6 lowercase chars) and `app_name` (3–12 lowercase chars). These drive every resource name via `locals.tf`, keeping Key Vault and storage names compliant.
2. **Select regions** – Override `dev_region`, `qa_*`, and `prod_*` when the defaults (`eastus2`/`westus2`) are not acceptable.
3. **Customize network CIDRs** – `network_configuration` contains defaults for each environment. Override specific address spaces or subnet prefix lengths inside your tfvars file to align with enterprise IPAM.
4. **Define on-premises CIDRs** – Populate `onprem_ip_ranges` with the ranges allowed to reach the private endpoint subnet NSGs.
5. **Control models per environment** – `allowed_models` + `model_versions` determine which Azure OpenAI deployments are created. Add/remove entries to control capacity and approved models.
6. **Set operational flags** –
  - `use_managed_identity` = `true` when the build runner authenticates via MSI; otherwise provide `ARM_CLIENT_ID/SECRET` env vars.
   - `enable_resource_locks` to protect critical resources (future enhancement placeholder).
   - `enable_gateway_subnet` when the spoke hosts its own VPN/ExpressRoute gateway.
7. **Store variables** – Create a tfvars file per app/environment (see walkthrough below) inside `deployments/<app>/tfvars/<env>.tfvars` or use `terraform/envs/<env>.tfvars` for shared defaults.

## Running Terraform

All commands should be executed from the repository root using PowerShell-compatible syntax commonly used in CI runners.

```powershell
# Format HCL to enforce a clean diff
terraform -chdir=terraform fmt -recursive

# Initialize backend + providers (required before validate/plan)
terraform -chdir=terraform init \  
  -backend-config="storage_account_name=<state-account>" \  
  -backend-config="container_name=<state-container>" \  
  -backend-config="key=<app>/<env>.tfstate"

# Validate syntax & provider configuration
terraform -chdir=terraform validate

# Create a plan for the desired environment tfvars
terraform -chdir=terraform plan -var-file=deployments/<app>/tfvars/dev.tfvars -out=plan.dev

# After change control approval
terraform -chdir=terraform apply plan.dev
```

> **Tip:** `terraform validate` will fail with missing provider errors until `terraform init` has downloaded `azurerm` and `azapi`. Always run init after switching machines or cleaning the `.terraform` folder.

## Sample Walkthrough: Onboard a New AI App

**Scenario:** A new customer workload `example-riskbot` must be provisioned in Dev and QA primary regions with `gpt-4o-mini` allowed only in QA.

1. **Create the tfvars bundle** under `deployments/riskbot/tfvars/dev.tfvars`:

    ```hcl
    customer  = "example"
    app_name  = "riskbot"

    dev_region          = "eastus2"
    qa_primary_region   = "eastus2"
    qa_secondary_region = "westus2"
    prod_primary_region = "eastus2"
    prod_secondary_region = "westus2"

    onprem_ip_ranges = [
      "10.20.0.0/16",   # Build runner segment
      "10.30.10.0/24"    # Corporate jump boxes
    ]

    allowed_models = {
      dev            = ["gpt-35-turbo", "text-embedding-ada-002"]
      qa_primary     = ["gpt-35-turbo", "gpt-4o-mini"]
      qa_secondary   = ["gpt-35-turbo"]
      prod_primary   = ["gpt-35-turbo"]
      prod_secondary = ["gpt-35-turbo"]
    }

    tags = {
      owner        = "platform@example.com"
      cost_center  = "AI1234"
      data_domain  = "Risk"
    }
    ```

1. **Adjust network CIDRs** if IPAM assigned different prefixes. Add overrides inside the same tfvars file, for example:

    ```hcl
    network_configuration = merge(var.network_configuration, {
      dev = merge(var.network_configuration.dev, {
        address_space = ["10.150.0.0/16"],
        subnets = {
          private_endpoints = ["10.150.1.0/26"],
          ai_services       = ["10.150.2.0/24"],
          management        = ["10.150.3.0/27"]
        }
      })
    })
    ```

1. **Initialize and validate** using that tfvars:

    ```powershell
    terraform -chdir=terraform init -upgrade \
      -backend-config="storage_account_name=<state-account>" \
      -backend-config="container_name=<state-container>" \
      -backend-config="key=deployments/riskbot/dev.tfstate"

    terraform -chdir=terraform plan -var-file=deployments/riskbot/tfvars/dev.tfvars -out=plan.riskbot
    ```

1. **Review the plan** to confirm the following per environment:
   - New resource groups with tags containing `environment` and `role`.
   - VNets with private endpoint subnets sized /27 or larger.
   - Key Vault, storage, and Azure OpenAI resources marked with `public_network_access_enabled = false` and CMK references.
   - Private endpoints containing DNS zone groups for every required zone.
1. **Apply after approvals**, then hand off the private endpoint IPs to the DNS team for conditional forwarder testing:

  ```powershell
  terraform -chdir=terraform apply plan.riskbot
  ```

1. **Validate from on-prem** once the deployment finishes:

  ```powershell
  nslookup exampleriskbotkvdev.vault.azure.net   # Should return 10.x IP
  Test-NetConnection -ComputerName <storage-pe-ip> -Port 443
  ```

1. **Provide the Azure OpenAI endpoint + deployment names** to the application team. They will reference the cognitive account private endpoint FQDNs plus model deployment names defined in `openai.tf` (e.g., `gpt-35-turbo-dev`).

Following this pattern for each new AI application keeps the Terraform root module untouched while delivering auditable, repeatable onboarding steps.

## Post-Deployment Validation

- Ensure each Key Vault has a `CanNotDelete` lock if `enable_resource_locks` is enabled (future enhancement area).
- Confirm `publicNetworkAccess` is `Disabled` on Key Vault, storage, and Azure OpenAI via `az` CLI or Azure Portal.
- Run `az monitor diagnostic-settings list --resource <resource-id>` to wire diagnostics to a Log Analytics workspace once the monitoring module is added.
- From the build runner, `nslookup` the `privatelink` FQDNs for vault, storage, and OpenAI; they must resolve to the 10.x ranges defined for each environment.
- Periodically run `terraform plan -var-file=...` to detect configuration drift; store `terraform show -json` artifacts in the `evidence/` folder if your change process requires audit logs.

## Troubleshooting

- **Provider download issues:** remove `.terraform/` inside `terraform/` and rerun `terraform -chdir=terraform init -upgrade` (the runner must traverse the corporate proxy).
- **DNS resolution from on-prem resolves to public IPs:** verify the conditional forwarder for `privatelink.*` zones points to Azure DNS (168.63.129.16) and that routing to Azure via VPN/ExpressRoute is intact.
- **CMK access denied:** confirm the `Key Vault Crypto Service Encryption User` role assignments reference the correct UAMI object IDs and that Key Vault RBAC is enabled.
- **Private endpoint subnet exhausted:** expand the CIDR in `network_configuration` (recommend /26 for storage-heavy workloads) before reapplying; Terraform will attempt to recreate the subnet if the prefix length changes, so plan accordingly.

## Next Steps

- Add monitoring/diagnostic settings modules that stream logs to the per-environment Log Analytics workspace (see `terraform-optimization-prd.md`).
- Automate evidence capture (`terraform plan -out`, `terraform show -json`) within the CI pipeline for audit readiness.
- Extend `deployments/<app>/tfvars/` and `terraform/envs/` with approved tfvars templates for each business unit to accelerate onboarding.

## Maintaining This README

- Update the **Repository Layout** tree whenever Terraform files/scripts are added, renamed, or removed so downstream consumers always see the exact structure they should mirror.
- Refresh **Prerequisites**, **Configuration Steps**, and **Running Terraform** examples when tooling versions, backend conventions, or wrapper scripts change (for example, if `scripts/validate-regions.ps1` becomes mandatory before `terraform plan`).
- Keep the **Sample Walkthrough** aligned with the latest naming standards, model options, and tfvars schema so platform teams can copy/paste without guesswork.
- Record new operational workflows (bundling, telemetry capture, Jenkins snippets) under **Next Steps** or a dedicated section as soon as they are implemented to avoid drift between documentation and automation.
- When significant features land (tunnels, monitoring, evidence automation), add concise subsections that explain intent, high-level wiring, and where detailed docs live inside `docs/`.
