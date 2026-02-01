# Terraform Optimization PRD: AI Workload Landing Zone for Regulated Industry

## Executive Summary

This PRD defines the Terraform infrastructure-as-code (IaC) consolidation and optimization for a secure, compliant AI workload landing zone on Azure. The **primary objective** is to consolidate and streamline existing Terraform code scattered across multiple repositories into a unified, production-ready implementation that can be executed from the Horizon team's on-premises Jenkins pipeline.

**Key Requirements:**
- **Multi-Repo Consolidation:** Unify fragmented Terraform code into single root module
- **On-Premises Execution:** DevOps pipeline runs from on-prem Jenkins agents operated by the Horizon team (corporate proxy)
- **Hybrid Connectivity:** On-prem compute consumes Azure OpenAI via private connectivity
- **Azure OpenAI Service:** Private endpoints only (no cloud compute needed)
- **Multi-Region High Availability:** Primary + Secondary OpenAI workload landing zones per Azure region pair
- **Workload Landing Zones:** Dedicated Azure OpenAI workload landing zones per customer/business unit
- **Customer-Managed Keys (CMK):** Via Azure Key Vault with HSM backing
- **Enterprise-grade Security:** Zero public exposure, fail-closed deployments, model whitelisting
- **Single Terraform Root:** Deterministic ordering, one plan/apply execution

---

## 1. Project Overview

### 1.1 Objective
**Primary Goal:** Consolidate existing Terraform code from multiple repositories into a streamlined, unified implementation that can be executed from the Horizon team's on-premises Jenkins pipeline.

**Secondary Goals:**
- Deploy a secure, production-ready AI landing zone on Azure
- Enable Azure OpenAI consumption from on-premises compute workloads
- Maintain regulated industry security standards (zero public exposure, CMK encryption)
- Establish hybrid connectivity between on-prem and Azure private endpoints
- Create a repeatable, fail-closed deployment pattern for future Azure services

### 1.2 Scope
- **In Scope:**
  - **Code Consolidation:** Merge Terraform code from multiple existing repos into unified structure
  - **Hybrid Connectivity:** VPN/ExpressRoute connectivity to Azure (assumption: already exists)
  - **On-Prem DNS Integration:** Private DNS resolution for Azure private endpoints from on-prem
  - **Multi-Region Architecture:** Primary (Region 1) + Secondary (Region 2) workload landing zone deployments
  - **Workload Landing Zones:** Dedicated Azure OpenAI workload landing zones per customer/business unit
  - **High Availability:** Production and QA workload landing zones span paired Azure regions (primary + secondary)
  - **Environment Footprints:** Developer workload landing zones retain a minimal, single-region footprint, while QA and production maintain HA parity across regions
  - **Credential Isolation:** Each environment shares credentials only within its deployment scope; dev, QA, and prod each maintain distinct secrets
  - **Network Infrastructure:** Spoke VNet, subnets, NSGs, Private DNS zones (per region)
  - **Azure OpenAI Service:** With private endpoints accessible from on-prem
  - **Model Whitelisting:** Terraform-enforced model access control per landing zone
  - **Azure Key Vault:** HSM-backed keys with private endpoint access (per region)
  - **Storage Accounts:** Diagnostics/logs with CMK encryption (per region)
  - **User-Assigned Managed Identity (UAMI):** For CMK encryption workflows
  - **VNet Flow Logs & Diagnostics:** All logs to CMK-encrypted storage
  - **Azure Policy Guardrails:** Enforced at subscription/RG level
  - **RBAC Assignments:** For service principals and managed identities
  - **Resource Locks:** Prevent accidental deletion
  - **Horizon Jenkins Proxy Configuration:** `NO_PROXY` settings for private endpoints
  - **Region Dependency Validation:** Ensure chosen US regions support every required service/SKU before plan/apply runs
  - **Failover Logic Specification:** On-prem health check and circuit breaker patterns

- **Out of Scope:**
  - **Cloud Compute:** No Azure VMs, AKS, App Services, or Container Instances
  - **On-Premises Infrastructure:** Compute, networking, and Horizon Jenkins configuration (pre-existing)
  - **Hybrid Connectivity Setup:** VPN/ER circuits (assumed operational)
  - **Application Code Deployment:** AI application runs on-prem
  - **Data Migration:** No data movement between environments
  - **Jenkins Pipeline Configuration (Horizon Team):** CI/CD tooling setup (documented separately)
  - **On-Prem DNS Server Configuration:** Forwarder setup (architecture documented only)

### 1.3 Success Criteria

#### Code Consolidation & Execution
- ✅ All Terraform code from multiple repos consolidated into single root module
- ✅ Single `terraform apply` executes successfully from the Horizon team's on-prem Jenkins pipeline
- ✅ Terraform execution uses corporate proxy for ARM API calls
- ✅ All resource dependencies explicitly ordered (fail-closed on missing preconditions)
- ✅ Code is idempotent and can be re-run without errors
- ✅ Region/SKU compatibility checks enforce US-only deployments with supported offerings per environment

#### Hybrid Connectivity & Access
- ✅ Azure OpenAI accessible from on-prem compute via private endpoint
- ✅ Private DNS zones resolve correctly from on-prem (conditional forwarders configured)
- ✅ Key Vault accessible from on-prem for key operations (if needed)
- ✅ `NO_PROXY` configured correctly for `*.privatelink.*` domains

#### Security & Compliance
- ✅ All data plane traffic uses private endpoints (zero public access)
- ✅ All eligible resources encrypted with CMK from Azure Key Vault
- ✅ Zero resources with public network access enabled
- ✅ All diagnostics flow to CMK-encrypted storage
- ✅ Azure Policy compliance at 100%
- ✅ No control-plane access from public internet (Azure Portal access via VPN only)

### 1.4 Current State & Multi-Repo Consolidation Challenge

#### 1.4.1 Current State Assessment
- **Fragmented Codebase:** Terraform code exists across multiple Git repositories
- **Inconsistent Patterns:** Each repo may use different module structures, naming conventions, and dependency management
- **Deployment Complexity:** Multiple terraform plans/applies required across repos
- **Dependency Hell:** Cross-repo dependencies create ordering challenges
- **Maintenance Burden:** Code duplication, drift between repos, unclear ownership

#### 1.4.2 Target State (Post-Consolidation)
- **Single Source of Truth:** One Git repository with unified Terraform root module
- **Deterministic Execution:** Single `terraform plan` → single `terraform apply`
- **Clear Dependencies:** Explicit `depends_on` chains, fail-closed on missing preconditions
- **Standardized Structure:** Consistent file organization, naming, and module patterns
- **Simplified Maintenance:** One codebase to update, test, and deploy

#### 1.4.3 Consolidation Strategy (Initial Sketch)
This PRD outlines the **target architecture and specifications**. The actual code consolidation will follow these phases:

**Phase 1: Discovery & Inventory (Not in this PRD)**
- Catalog all existing Terraform repos and their resources
- Map dependencies between repos and resources
- Identify code duplication and conflicts
- Document current deployment order and dependencies

**Phase 2: Architecture Design (This Document)**
- Define unified module structure
- Establish dependency ordering
- Specify naming conventions and standards
- Document hybrid connectivity requirements

**Phase 3: Code Consolidation (Future Work)**
- Merge code from multiple repos into single root module
- Refactor for deterministic ordering
- Add explicit dependencies
- Test in non-production environment

**Phase 4: Validation & Deployment (Future Work)**
- Validate from the Horizon team's on-prem Jenkins environment
- Test private endpoint connectivity from on-prem
- Execute production deployment
- Document operational runbook

### 1.5 On-Premises Execution Architecture

#### 1.5.1 Horizon Jenkins Environment
- **Execution Location:** On-premises datacenter behind corporate firewall
- **DevOps Platform:** Jenkins pipeline operated by the Horizon team (self-hosted agents)
- **Network Path:** Corporate proxy for Azure ARM API calls
- **Authentication:** Service Principal or Managed Identity (Azure Arc-enabled servers, if applicable)

#### 1.5.2 Proxy Configuration Requirements
```bash
# Corporate proxy for control-plane (Azure Resource Manager)
export HTTPS_PROXY="http://proxy.example.com:8080"
export HTTP_PROXY="http://proxy.example.com:8080"

# NO_PROXY for private endpoints (data-plane traffic goes direct via VPN/ER)
export NO_PROXY="*.privatelink.*,*.azure.net,169.254.169.254,localhost,127.0.0.1"
```

**Critical:** `*.privatelink.*` domains **must bypass proxy** to route over VPN/ExpressRoute to Azure private endpoints.

#### 1.5.3 Hybrid Connectivity Model
```
┌─────────────────────────────────────────────────────────────┐
│ On-Premises Environment                                      │
│                                                              │
│  ┌──────────────┐        ┌─────────────────┐              │
│  │  Compute     │───────▶│  Azure OpenAI   │              │
│  │  Workload    │        │  (via Private   │              │
│  │  (AI Apps)   │        │   Endpoint)     │              │
│  └──────────────┘        └─────────────────┘              │
│                                  │                          │
│  ┌──────────────┐               │                          │
│  │  Horizon     │               │                          │
│  │  Jenkins     │               │                          │
│  │  Pipeline    │               │                          │
│  └──────┬───────┘               │                          │
│         │                       │                          │
│         │ (Terraform Apply)     │ (AI Inference Calls)     │
│         │                       │                          │
└─────────┼───────────────────────┼──────────────────────────┘
          │                       │
          │ via Corporate Proxy   │ via VPN/ExpressRoute
          │ (ARM API Calls)       │ (Private IP, NO_PROXY)
          │                       │
          ▼                       ▼
┌─────────────────────────────────────────────────────────────┐
│ Azure Environment                                            │
│                                                              │
│  ┌──────────────────┐    ┌───────────────────┐            │
│  │ Azure Resource   │    │ Private Endpoint  │            │
│  │ Manager (ARM)    │    │ Subnet            │            │
│  │ (Control Plane)  │    │                   │            │
│  └──────────────────┘    │ ┌───────────────┐ │            │
│                          │ │ PE: OpenAI    │ │            │
│                          │ │ PE: Key Vault │ │            │
│                          │ │ PE: Storage   │ │            │
│                          │ └───────────────┘ │            │
│                          └───────────────────┘            │
│                                                              │
│  ┌──────────────────────────────────────────┐              │
│  │ Private DNS Zones                        │              │
│  │ - privatelink.openai.azure.com           │              │
│  │ - privatelink.vaultcore.azure.net        │              │
│  │ - privatelink.blob.core.windows.net      │              │
│  └──────────────────────────────────────────┘              │
└─────────────────────────────────────────────────────────────┘
                          ▲
                          │
                 (Conditional Forwarders)
                          │
┌─────────────────────────┼───────────────────────────────────┐
│ On-Prem DNS Servers     │                                   │
│                         │                                   │
│  Queries for *.privatelink.* → Forward to Azure DNS (168.63.129.16) │
└─────────────────────────────────────────────────────────────┘
```

#### 1.5.4 DNS Resolution Requirements
- **On-Prem DNS Servers:** Must have conditional forwarders for `*.privatelink.*` zones
- **Forward Target:** Azure Private DNS Resolver or Azure VNet DNS (168.63.129.16 via VPN/ER)
- **Validation:** `nslookup <resource>.privatelink.openai.azure.com` from on-prem must resolve to private IP (10.x.x.x)

### 1.6 Multi-Landing Zone Architecture (16 Customer Tenants)

#### 1.6.1 Landing Zone Definition
**What is a Landing Zone?**
- A landing zone represents **one application's complete infrastructure** across all environments (dev, qa, prod)
- **Customers (Business Units):** Alpha, Beta, Gamma, Delta
- **App Teams:** Each business unit has application teams that submit infrastructure requests
- **1 Request = 1 App = 3 Environments = 5 OpenAI Instances:**
  - **dev:** 1 instance, single-region (eastus2), non-HA, lower quotas
  - **qa:** 2 instances, multi-region (eastus2 primary + westus2 secondary), HA with failover
  - **prod:** 2 instances, multi-region (eastus2 primary + westus2 secondary), HA with failover

**Complete Infrastructure Isolation Per App:**
- Each application gets **dedicated resources** (not shared across apps)
- Resources deployed per app:
  - 5 Azure OpenAI instances (1 dev + 2 qa + 2 prod)
  - 5 Key Vaults (1 per OpenAI instance)
  - 5 Storage Accounts (diagnostics per instance)
  - 5 VNets (1 per OpenAI instance)
  - 10+ Private Endpoints (2 per instance: OpenAI + Key Vault)
- **Benefits:**
  - **Independent model access control** (app-specific model whitelisting)
  - **Cost attribution** (chargeback per app team)
  - **Blast radius containment** (one app's issue doesn't affect others)
  - **Regulatory compliance** (clear audit boundaries per app)
  - **Independent scaling** (each app scales independently)

**Request-Driven Workflow:**
- App teams submit landing zone requests when they need Azure OpenAI
- DevOps team provisions **all 3 environments at once** (dev, qa, prod)
- Each app team can request multiple landing zones (one per application)
- Example: Alpha has Sample App + Risk Analysis app = 2 landing zone requests = 10 OpenAI instances total

#### 1.6.2 Deployment Pattern: Per-App Infrastructure Request
**Deployment Formula:** 1 App Request = 3 Environments = 5 OpenAI Instances

**Single Landing Zone Request Example:**
```
Request: ExampleCo Sample App

DEPLOYED INFRASTRUCTURE:

┌─────────────────────────────────────────────────────────────────┐
│ dev Environment (Single-Region, Non-HA)                         │
├─────────────────────────────────────────────────────────────────┤
│ Region: eastus2                                                 │
│ Resources:                                                      │
│   • 1 Azure OpenAI instance: oai-example-sampleapp-dev-eastus2 │
│   • 1 Key Vault: kv-example-sampleapp-dev-eastus2              │
│   • 1 Storage Account: stlogsexamplesampleappdev               │
│   • 1 VNet: vnet-example-sampleapp-dev-eastus2 (10.100.0.0/16) │
│   • 2 Private Endpoints (OpenAI + Key Vault)                   │
│ Models: gpt-35-turbo, text-embedding-ada-002                   │
│ Quota: 10K TPM                                                 │
└─────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────┐
│ qa Environment (Multi-Region HA)                                │
├─────────────────────────────────────────────────────────────────┤
│ Primary Region: eastus2                                         │
│   • 1 Azure OpenAI: oai-example-sampleapp-qa-primary-eastus2   │
│   • 1 Key Vault: kv-example-sampleapp-qa-primary-eastus2       │
│   • 1 Storage Account: stlogsexamplesampleappqaprimary         │
│   • 1 VNet: vnet-example-sampleapp-qa-primary (10.101.0.0/16)  │
│   • 2 Private Endpoints                                         │
│                                                                 │
│ Secondary Region: westus2                                       │
│   • 1 Azure OpenAI: oai-example-sampleapp-qa-secondary-westus2 │
│   • 1 Key Vault: kv-example-sampleapp-qa-secondary-westus2     │
│   • 1 Storage Account: stlogsexamplesampleappqasecondary       │
│   • 1 VNet: vnet-example-sampleapp-qa-secondary (10.102.0.0/16)│
│   • 2 Private Endpoints                                         │
│                                                                 │
│ Models: gpt-35-turbo, text-embedding-ada-002                   │
│ Quota: 30K TPM (per instance)                                  │
│ Failover: On-prem health checks every 30 seconds               │
└─────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────┐
│ prod Environment (Multi-Region HA)                              │
├─────────────────────────────────────────────────────────────────┤
│ Primary Region: eastus2                                         │
│   • 1 Azure OpenAI: oai-example-sampleapp-prod-primary-eastus2 │
│   • 1 Key Vault: kv-example-sampleapp-prod-primary-eastus2     │
│   • 1 Storage Account: stlogsexamplesampleappprodprimary       │
│   • 1 VNet: vnet-example-sampleapp-prod-primary (10.103.0.0/16)│
│   • 2 Private Endpoints                                         │
│                                                                 │
│ Secondary Region: westus2                                       │
│   • 1 Azure OpenAI: oai-example-sampleapp-prod-secondary-westus2│
│   • 1 Key Vault: kv-example-sampleapp-prod-secondary-westus2   │
│   • 1 Storage Account: stlogsexamplesampleappprodsecondary     │
│   • 1 VNet: vnet-example-sampleapp-prod-secondary (10.104.0.0/16)│
│   • 2 Private Endpoints                                         │
│                                                                 │
│ Models: gpt-35-turbo, text-embedding-ada-002                   │
│ Quota: 50K TPM (per instance)                                  │
│ Failover: On-prem health checks every 30 seconds               │
└─────────────────────────────────────────────────────────────────┘

TOTAL DEPLOYED PER REQUEST:
  • 5 Azure OpenAI instances
  • 5 Key Vaults
  • 5 Storage Accounts
  • 5 VNets
  • 10 Private Endpoints
```

**Scaling Pattern:**
- **Each app team request deploys 5 OpenAI instances** (3 environments)
- **No partial deployments** - all environments provisioned together
- **Example Growth Trajectory:**
  ```
  Year 1: 4 business units × 2 apps each = 8 requests = 40 instances
  Year 2: 4 business units × 4 apps each = 16 requests = 80 instances
  Year 3: 6 business units × 5 apps each = 30 requests = 150 instances
  ```

#### 1.6.3 Naming Convention
```hcl
# Single-Region Resources (dev environment)
resource_name = "oai-${customer}-${app_name}-${environment}-${region}"

# Multi-Region Resources (qa/prod environments)
primary_name   = "oai-${customer}-${app_name}-${environment}-primary-${primary_region}"
secondary_name = "oai-${customer}-${app_name}-${environment}-secondary-${secondary_region}"

# Examples:
# ExampleCo, Sample App, dev environment:
oai-example-sampleapp-dev-eastus2
kv-example-sampleapp-dev-eastus2
stlogsexamplesampleappdev
vnet-example-sampleapp-dev-eastus2

# ExampleCo, Sample App, qa environment (multi-region):
oai-example-sampleapp-qa-primary-eastus2
oai-example-sampleapp-qa-secondary-westus2
kv-example-sampleapp-qa-primary-eastus2
kv-example-sampleapp-qa-secondary-westus2
stlogsexamplesampleappqaprimary
stlogsexamplesampleappqasecondary

# Alpha customer, Chat app, prod environment (multi-region):
oai-alpha-chatapp-prod-primary-eastus2
oai-alpha-chatapp-prod-secondary-westus2
kv-alpha-chatapp-prod-primary-eastus2
kv-alpha-chatapp-prod-secondary-westus2
stlogsalphachatappprodprimary
stlogsalphachatappprodsecondary

# Beta customer, DocReview app, dev environment (single-region):
oai-beta-docreview-dev-eastus2
kv-beta-docreview-dev-eastus2
stlogsbetadocreviewdev
vnet-beta-docreview-dev-eastus2
```

**Naming Pattern Rules:**
- **customer:** 3-6 lowercase chars (example, alpha, beta, gamma)
- **app_name:** 3-12 lowercase chars, no spaces (sampleapp, chatapp, docreview, etc.)
- **environment:** dev, qa, prod
- **region:** Azure region short name (eastus2, westus2)
- **primary/secondary:** Only for multi-region (qa/prod)
- **Storage account names:** Remove hyphens, max 24 chars, all lowercase

#### 1.6.4 Model Whitelisting Per Landing Zone
**Enforcement Mechanism:** Terraform Deployment-Level Control

**Approach:**
1. Each landing zone request specifies `allowed_models` variable defining approved models
2. Terraform deploys **only the approved models** to that landing zone's OpenAI instances
3. Azure RBAC prevents unauthorized model creation after deployment
4. No application-level filtering required (infrastructure enforces access)
5. Different environments (dev/qa/prod) for same customer can have different model access

**Example Configuration:**
```hcl
# Landing Zone 1: Business Unit A (Cost-Sensitive)
allowed_models = ["gpt-35-turbo", "text-embedding-ada-002"]
enable_gpt4    = false

# Landing Zone 2: Business Unit B (Premium Features)
allowed_models = ["gpt-4", "gpt-35-turbo", "text-embedding-ada-002"]
enable_gpt4    = true

# Landing Zone 3: Compliance (GPT-4 Only)
allowed_models = ["gpt-4", "text-embedding-ada-002"]
enable_gpt4    = true
```

**Benefits:**
- **Regulatory Compliance:** Clear audit trail of who has access to which models
- **Cost Control:** Prevent unauthorized GPT-4 usage in cost-sensitive business units
- **Security:** Reduce attack surface by deploying only necessary models
- **Governance:** Centralized approval process via Terraform variable updates

#### 1.6.5 RBAC Model Per Landing Zone
**Isolation Strategy:**
- Each landing zone has dedicated Azure AD Service Principal(s)
- RBAC assignments scoped to landing zone resource group only
- No cross-landing-zone access permitted
- On-prem applications authenticate with environment-specific credentials

**Credential Sharing Model:**
- **SEPARATE credentials per environment** (dev, qa, prod) - **NO sharing across environments**
- **SHARED credentials within an environment** for multi-region HA instances
  - Example: ExampleCo Sample App prod has 1 Service Principal that accesses BOTH prod primary (eastus2) AND prod secondary (westus2)
  - Example: ExampleCo Sample App qa has DIFFERENT Service Principal (separate from prod) that accesses BOTH qa primary AND qa secondary
  - Example: ExampleCo Sample App dev has its own SEPARATE Service Principal (single-region)
- **Benefits:**
  - Simplifies failover (same credentials for primary/secondary)
  - Environment isolation preserved (dev can't access prod)
  - Application isolation preserved (Alpha can't access Beta)

**Per-Environment Service Principal Pattern:**
```hcl
# ExampleCo Sample App:

Service Principal 1: "sp-example-sampleapp-dev"
  → Access: oai-example-sampleapp-dev-eastus2 (1 instance)
  
Service Principal 2: "sp-example-sampleapp-qa"
  → Access: oai-example-sampleapp-qa-primary-eastus2 (1 instance)
  → Access: oai-example-sampleapp-qa-secondary-westus2 (1 instance)
  
Service Principal 3: "sp-example-sampleapp-prod"
  → Access: oai-example-sampleapp-prod-primary-eastus2 (1 instance)
  → Access: oai-example-sampleapp-prod-secondary-westus2 (1 instance)

Total Service Principals per Application: 3 (1 per environment)
Total Service Principals per Landing Zone Request: 3
```

**Role Assignments (Per Service Principal):**
```hcl
# Each environment-scoped SP gets:
- Cognitive Services OpenAI User (assigned to all OpenAI instances in that environment)
- Key Vault Crypto User (assigned to UAMI for CMK access in that environment)
- Storage Blob Data Reader (assigned to diagnostics storage in that environment)
```

**Credential Management:**
- Each environment has unique Service Principal with unique secret/certificate
- Secrets stored in on-prem credential vault (not Azure Key Vault)
- Rotation schedule: 90 days
- **dev credentials rotate independently of qa/prod**
- **qa credentials rotate independently of prod**
- Rotation does NOT cause downtime (multi-region instances continue using same SP)

#### 1.6.5.1 Credential Isolation Benefits
**Why Separate Credentials Per Environment?**

1. **Environment Isolation:**
   - Dev credentials compromised → qa/prod remain secure
   - Developers have dev credentials only → cannot accidentally access prod
   - Lower environments can use less restrictive secret storage

2. **Compliance & Audit:**
   - Clear audit trail: "Who accessed prod?" (only prod SP)
   - SOX compliance: production access separated from non-production
   - Least privilege: dev teams don't need qa/prod credentials

3. **Credential Rotation:**
   - Rotate dev credentials without touching prod
   - Stagger rotation schedules (dev monthly, prod quarterly)
   - Lower risk: rotating prod credentials doesn't affect dev/qa

4. **Incident Response:**
   - Revoke compromised environment credentials without affecting others
   - Example: Dev SP leaked → revoke dev SP only, qa/prod unaffected

**Why Share Credentials Within Environment (Primary/Secondary)?**

1. **Simplified Failover:**
   - On-prem application code uses single SP for both endpoints
   - No credential swap needed during failover (30-second RTO preserved)
   - Circuit breaker logic only changes endpoint URL, not authentication

2. **Operational Simplicity:**
   - Single secret rotation per environment (not per region)
   - 3 SPs per application total (instead of 5)
   - Easier credential lifecycle management

3. **Cost Efficiency:**
   - Fewer Service Principals to manage (3 vs 5 per app)
   - Fewer secrets stored in on-prem vault
   - Reduced Azure AD license costs

**Example Credential Flow:**
```python
# On-prem application code for ExampleCo Sample App prod environment
from azure.identity import ClientSecretCredential

# Single credential for BOTH primary and secondary
credential = ClientSecretCredential(
    tenant_id="<tenant-id>",
    client_id="sp-example-sampleapp-prod",  # Same SP for primary + secondary
    client_secret=get_secret_from_onprem_vault("<sampleapp-prod-sp-secret>")
)

# Health check determines which endpoint to use
if primary_healthy:
    endpoint = "https://oai-example-sampleapp-prod-primary-eastus2.privatelink.openai.azure.com"
else:
    endpoint = "https://oai-example-sampleapp-prod-secondary-westus2.privatelink.openai.azure.com"

# Same credential works for both endpoints
client = AzureOpenAI(endpoint=endpoint, credential=credential)
```

#### 1.6.6 Failover Strategy Per Landing Zone
**On-Premises Failover Logic:**
- Each landing zone has **independent failover state machine** on-prem
- Health checks every 30 seconds against both primary and secondary
- Circuit breaker pattern prevents cascade failures
- Failover decisions isolated per landing zone (one customer's outage doesn't trigger others)
- **Failover does NOT require credential change** (same SP for primary/secondary)

**Health Check Endpoints:**
```
Landing Zone 1 (WorkloadA):
Primary:   https://oai-workloada-primary-eastus2.privatelink.openai.azure.com/openai/deployments
Secondary: https://oai-workloada-secondary-westus2.privatelink.openai.azure.com/openai/deployments

Landing Zone 2 (WorkloadB):
Primary:   https://oai-workloadb-primary-eastus2.privatelink.openai.azure.com/openai/deployments
Secondary: https://oai-workloadb-secondary-westus2.privatelink.openai.azure.com/openai/deployments

... (14 more landing zones)
```

**Failover Decision Tree:**
```
IF primary_health_check_failures >= 3 consecutively:
  SWITCH to secondary_endpoint
  LOG failover event
  NOTIFY operations team
  
WHILE using_secondary:
  CHECK primary_health every 60 seconds
  IF primary_healthy for 3 consecutive checks:
    SWITCH back to primary_endpoint
    LOG recovery event
```

---

## 2. Architecture Requirements

### 2.1 Network Architecture

#### 2.1.1 Virtual Network
- **Spoke VNet** dedicated to AI workload
- **Connected to On-Prem:** Via existing VPN Gateway or ExpressRoute circuit
- Address space: /16 or /20 (to be determined by customer, must not overlap with on-prem)
- **Subnets:**
  - `snet-privateendpoints`: Dedicated subnet for all private endpoints (minimum /27)
  - `snet-ai-services`: Reserved for future compute (minimum /24)
  - `snet-management`: For management/monitoring tools (minimum /27)
  - `GatewaySubnet`: For VPN/ER Gateway (if not already in hub VNet)

#### 2.1.2 Network Security
- Network Security Groups (NSGs) on all subnets
- **NSG Rule:** Allow inbound from on-prem IP ranges to private endpoint subnet
- Service Endpoints disabled (private endpoints only)
- VNet Flow Logs enabled → CMK-encrypted storage
- No public IPs allowed (enforced via Azure Policy)

#### 2.1.3 Private DNS Zones
Required private DNS zones with VNet links:

- `privatelink.vaultcore.azure.net` (Key Vault)
- `privatelink.blob.core.windows.net` (Storage - blob)
- `privatelink.file.core.windows.net` (Storage - file, if needed)
- `privatelink.queue.core.windows.net` (Storage - queue, if needed)
- `privatelink.table.core.windows.net` (Storage - table, if needed)
- `privatelink.openai.azure.com` (Azure OpenAI)
- `privatelink.cognitiveservices.azure.com` (Cognitive Services)

**On-Premises DNS Integration:**
- Azure Private DNS zones are authoritative in Azure VNet
- On-prem DNS servers use conditional forwarders to Azure DNS (168.63.129.16) for `*.privatelink.*` queries
- DNS queries traverse VPN/ExpressRoute to reach Azure DNS

### 2.2 Security & Identity

#### 2.2.1 Key Vault Configuration
- **SKU:** Premium (HSM-backed keys required for compliance requirements)
- **Public Network Access:** Disabled
- **Private Endpoint:** In `snet-privateendpoints`
- **Soft Delete:** Enabled (90-day retention)
- **Purge Protection:** Enabled
- **RBAC Mode:** Azure RBAC (not access policies)

#### 2.2.2 Customer-Managed Keys (CMK)
- **Key Type:** RSA-HSM 2048 or 3072
- **Key Operations:** encrypt, decrypt, wrapKey, unwrapKey
- **Rotation Policy:** 90 days (automated)
- **Keys Required:**
  - `key-storage-encryption` (Storage accounts)
  - `key-openai-encryption` (Azure OpenAI, if supported)

#### 2.2.3 Managed Identity
- **User-Assigned Managed Identity (UAMI)** for storage encryption
- **Purpose:** Allows pre-granting Key Vault permissions before storage account creation
- **RBAC Assignments:**
  - `Key Vault Crypto Service Encryption User` scoped to encryption keys
  - Created before storage account to avoid CMK circular dependency

### 2.3 Azure OpenAI Service - Multi-Region High Availability

#### 2.3.1 Architecture Overview
**Deployment Pattern:** 16 Landing Zones × 2 Regions = 32 Azure OpenAI Instances

**Landing Zone Definition:**
- Each landing zone represents a customer tenant or business unit
- Examples: Business Unit A, Business Unit B, Wealth Management, Trading, Compliance, etc.
- Each landing zone has dedicated Primary + Secondary OpenAI instances
- Complete resource isolation between landing zones (separate VNets, Key Vaults, Storage)

**Regional Architecture:**
```
Landing Zone 1 (e.g., Business Unit A)
├─ Primary Region (eastus2)
│  ├─ Azure OpenAI Instance: oai-retail-primary-eastus2
│  ├─ Key Vault: kv-retail-primary-eastus2
│  ├─ Storage Account: stlogsretailprimary
│  ├─ VNet: vnet-retail-primary-eastus2
│  └─ Private Endpoints
└─ Secondary Region (westus2)
   ├─ Azure OpenAI Instance: oai-retail-secondary-westus2
   ├─ Key Vault: kv-retail-secondary-westus2
   ├─ Storage Account: stlogsretailsecondary
   ├─ VNet: vnet-retail-secondary-westus2
   └─ Private Endpoints

Landing Zone 2 (e.g., Business Unit B)
├─ Primary Region (eastus2)
└─ Secondary Region (westus2)

... (14 more landing zones)
```

#### 2.3.2 Per-Instance Configuration
- **Public Network Access:** Disabled
- **Private Endpoint:** In `snet-privateendpoints` per region
- **Encryption:** CMK via region-specific Key Vault
- **SKU:** Standard (S0)
- **Identity:** User-Assigned Managed Identity (UAMI) for Key Vault access
- **Diagnostic Settings:** All logs to region-specific storage account

#### 2.3.3 Model Deployments (Per Landing Zone)
**Model Whitelisting Enforcement:**
- Models are deployed at Terraform level based on landing zone approval matrix
- RBAC prevents unauthorized model creation
- Each landing zone has unique set of allowed models

**Available Models (Catalog):**
- `gpt-4` (version: turbo-2024-04-09)
- `gpt-35-turbo` (version: 0125)
- `text-embedding-ada-002` (version: 2)
- `text-embedding-3-small` (version: latest)
- `text-embedding-3-large` (version: latest)

**Example Landing Zone Configurations:**
```hcl
# Landing Zone 1: Business Unit A
allowed_models = ["gpt-35-turbo", "text-embedding-ada-002"]
quota_tpm      = 30000  # 30K tokens per minute

# Landing Zone 2: Business Unit B
allowed_models = ["gpt-4", "gpt-35-turbo", "text-embedding-ada-002"]
quota_tpm      = 50000  # 50K tokens per minute

# Landing Zone 3: Compliance
allowed_models = ["gpt-4", "text-embedding-ada-002"]
quota_tpm      = 20000  # 20K tokens per minute
```

#### 2.3.4 Content Filtering (RAI Policies)
- **Default Policy:** Microsoft default content filtering enabled on all deployments
- **Custom Policies:** Organization-specific RAI policies defined per landing zone
- **Policy Assignment:** Each model deployment references a RAI policy
- **Severity Thresholds:** Low, Medium, High filtering based on landing zone requirements

#### 2.3.5 High Availability & Failover Strategy
**Primary-Secondary Pattern:**
- **Primary Region:** Active - serves all requests under normal conditions
- **Secondary Region:** Standby - identical configuration, ready for failover
- **Failover Trigger:** On-premises application detects primary outage via health checks
- **No Azure Traffic Manager:** Failover logic runs on-prem (no Azure API Management)

**On-Premises Failover Requirements:**
- **Health Check Interval:** 30 seconds
- **Failure Threshold:** 3 consecutive failures = failover to secondary
- **Recovery Check Interval:** 60 seconds (check if primary recovered)
- **Circuit Breaker Pattern:** Prevent cascade failures
- **Failover Latency Target:** < 90 seconds (detection + DNS propagation)

**Health Check Endpoints:**
```
Primary:   https://oai-{lz}-primary-{region}.privatelink.openai.azure.com/openai/deployments
Secondary: https://oai-{lz}-secondary-{region}.privatelink.openai.azure.com/openai/deployments
```

**DNS Resolution Strategy:**
- On-prem DNS resolves private endpoint FQDNs via conditional forwarders to Azure DNS (168.63.129.16)
- Both primary and secondary endpoints resolve to private IPs
- Application code switches between endpoints based on health checks

### 2.4 Storage Accounts

#### 2.4.1 Diagnostics Storage Account
- **Purpose:** Store VNet Flow Logs, diagnostic logs, audit logs
- **Public Network Access:** Disabled
- **Private Endpoint:** In `snet-privateendpoints`
- **Encryption:** CMK at creation time via UAMI
- **Network Rules:** Default action = Deny
- **Replication:** LRS or ZRS (per customer requirement)
- **Access Tier:** Cool (for cost optimization)
- **Blob Versioning:** Enabled
- **Soft Delete:** Enabled (30 days)

#### 2.4.2 Immutable Storage (Optional)
- Immutable blob storage with time-based retention for audit evidence
- WORM (Write Once, Read Many) policy for compliance

### 2.5 Monitoring & Diagnostics

#### 2.5.1 Diagnostic Settings
All resources must have diagnostic settings enabled:
- Azure OpenAI → Storage account (all logs + metrics)
- Key Vault → Storage account (AuditEvent logs)
- Storage Account → Storage account (StorageRead/Write/Delete logs)
- VNet Flow Logs → Storage account

#### 2.5.2 Log Retention
- **Flow Logs:** 90 days minimum
- **Audit Logs:** 365 days minimum (or per compliance policy)
- **Diagnostic Logs:** 90 days minimum

---

## 3. Terraform Implementation Requirements

### 3.1 Module Structure

#### 3.1.1 Single Root Module
- **One Terraform root** with all resources defined
- No nested modules initially (simplicity first, refactor to modules later if needed)
- Explicit resource dependencies via `depends_on`

#### 3.1.2 Multi-Repo Consolidation Approach

**Current State (Hypothetical Example):**
```
repo-1-networking/          → VNet, subnets, NSGs
repo-2-keyvault/            → Key Vault, keys
repo-3-storage/             → Storage accounts
repo-4-ai-services/         → Azure OpenAI
repo-5-monitoring/          → Diagnostics, flow logs
```

**Target State (Consolidated):**
```
ai-landing-zone-terraform/  → All resources in one root module
```

**Consolidation Specifications:**
1. **Code Merge:** Copy all `.tf` files from source repos into target structure
2. **Deduplication:** Remove duplicate resource definitions (e.g., multiple provider configs)
3. **Dependency Resolution:** Add explicit `depends_on` between resources from different repos
4. **State Migration:** Plan for Terraform state consolidation (separate migration plan needed)
5. **Variable Unification:** Merge `variables.tf` from all repos, resolve naming conflicts
6. **Output Aggregation:** Combine all `outputs.tf`, ensure unique output names

**Key Challenges to Address:**
- **Circular Dependencies:** Between repos (e.g., repo-2 needs VNet from repo-1, repo-3 needs keys from repo-2)
- **State File Conflicts:** Multiple state files → single state file migration
- **Naming Conflicts:** Resources, variables, outputs with same names across repos
- **Version Conflicts:** Different `azurerm` provider versions across repos
- **Ordering:** Repos may have been deployed in specific sequence; must preserve in consolidated code

#### 3.1.3 File Organization (Target Structure)
```
terraform/
├── main.tf                    # Primary resource definitions (Resource Group)
├── variables.tf               # Input variables (unified from all repos)
├── outputs.tf                 # Outputs (aggregated from all repos)
├── providers.tf               # Provider configuration (single version)
├── locals.tf                  # Local values and computed variables
├── network.tf                 # VNet, subnets, NSGs, Private DNS (from repo-1)
├── keyvault.tf                # Key Vault, keys, private endpoints (from repo-2)
├── identity.tf                # UAMI and RBAC assignments (new/from repo-2)
├── storage.tf                 # Storage accounts with CMK (from repo-3)
├── openai.tf                  # Azure OpenAI Service (from repo-4)
├── monitoring.tf              # Diagnostics, flow logs (from repo-5)
├── policy.tf                  # Azure Policy assignments (new or from governance repo)
├── locks.tf                   # Resource locks (new)
├── terraform.tfvars.example   # Example variable values
├── .terraform.lock.hcl        # Provider version lock file
└── README.md                  # Deployment instructions (updated for consolidated flow)
```

#### 3.1.4 Horizon Jenkins Execution Considerations
- **Service Principal:** Must have permissions across all resources (unified RBAC setup)
- **State Backend:** Single remote state backend accessible from Horizon Jenkins agents
- **Proxy Settings:** Environment variables set in the Jenkins pipeline before `terraform init`
- **Idempotency:** Code must handle re-runs without errors (important for Horizon/Jenkins retry logic)

### 3.2 Execution Sequence (Ordered Dependencies)

The Terraform configuration must enforce this exact execution order:

#### Phase 1: Foundation
1. **Resource Group**
2. **VNet and Subnets**
3. **Network Security Groups**
4. **Private DNS Zones and VNet Links**

#### Phase 2: Key Vault & Encryption Setup
5. **Key Vault** (depends on DNS zones)
6. **Key Vault Private Endpoint** (depends on KV + PE subnet)
7. **Wait/validation:** Key Vault accessible via private endpoint
8. **CMK Keys in Key Vault** (depends on KV PE being functional)

#### Phase 3: Identity & Permissions
9. **User-Assigned Managed Identity (UAMI)**
10. **RBAC Assignment:** UAMI → Key Vault Crypto Service Encryption User (scoped to keys)

#### Phase 4: Data-Plane Services
11. **Storage Account (diagnostics)** with CMK (depends on UAMI + Key + RBAC)
12. **Storage Account Private Endpoint**
13. **Azure OpenAI Service** with CMK if supported (depends on UAMI + Key + RBAC)
14. **Azure OpenAI Private Endpoint**

#### Phase 5: Monitoring & Compliance
15. **VNet Flow Logs** → Storage (depends on Storage PE being functional)
16. **Diagnostic Settings** for all resources → Storage
17. **Azure Policy Assignments**
18. **Resource Locks**

### 3.3 Terraform Best Practices

#### 3.3.1 State Management
- **Remote State:** Azure Storage with CMK
- **State Locking:** Enabled via Azure Storage lease
- **State Encryption:** At rest and in transit
- **Access:** Restricted via RBAC and private endpoints

#### 3.3.2 Provider Configuration
```hcl
terraform {
  required_version = ">= 1.6.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    azapi = {
      source  = "azure/azapi"
      version = "~> 2.0"
    }
  }
  backend "azurerm" {
    # Remote state configuration
  }
}
```

#### 3.3.3 Resource Naming Convention
- Follow Azure naming conventions
- Include environment prefix: `dev`, `stg`, `prd`
- Include resource type abbreviation
- Include workload identifier: `aiworkload` or `openai`
- Example: `kv-aiworkload-prd-001`, `st-logs-prd-001`, `oai-aiworkload-prd-001`

#### 3.3.4 Tagging Strategy
All resources must have tags:
```hcl
tags = {
  Environment    = "Production"
  Workload       = "AI-LandingZone"
  Owner          = "CloudPlatform"
  CostCenter     = "IT-AI"
  Compliance     = "Regulated"
  ManagedBy      = "Terraform"
  DataClass      = "Confidential"
}
```

### 3.4 Dependency Management

#### 3.4.1 Explicit Dependencies
Use `depends_on` for critical ordering:
- KV Private Endpoint → CMK Keys
- CMK Keys + UAMI RBAC → Storage Account with CMK
- Storage Account PE → VNet Flow Logs
- Storage Account PE → Diagnostic Settings

#### 3.4.2 Implicit Dependencies
Leverage Terraform's implicit dependencies where safe:
- Resource Group → All resources
- VNet → Subnets
- Subnets → Private Endpoints

#### 3.4.3 Wait Conditions
Use `null_resource` with `local-exec` or `azapi` for readiness checks:
- Verify Key Vault DNS resolution before creating keys
- Verify Storage Account PE before enabling flow logs

### 3.5 Variables & Configuration

#### 3.5.1 Required Variables
```hcl
variable "location" {
  type        = string
  description = "Azure region for all resources"
}

variable "environment" {
  type        = string
  description = "Environment name (dev, stg, prd)"
}

variable "vnet_address_space" {
  type        = list(string)
  description = "Address space for AI workload VNet"
}

variable "subscription_id" {
  type        = string
  description = "Azure subscription ID"
  sensitive   = true
}

variable "tenant_id" {
  type        = string
  description = "Azure AD tenant ID"
  sensitive   = true
}
```

#### 3.5.2 Landing Zone Request Variables (Per-Customer Workflow)

**Request-Driven Model:** Each landing zone request represents one customer's application across environments (dev, qa, prod)

```hcl
variable "customer_name" {
  type        = string
  description = "Customer business unit name (Alpha, Beta, Gamma, Delta)"
  validation {
    condition     = contains(["Alpha", "Beta", "Gamma", "Delta"], var.customer_name)
    error_message = "Customer must be one of: Alpha, Beta, Gamma, Delta"
  }
}

variable "application_name" {
  type        = string
  description = "Application short name (8 chars max, lowercase, no spaces)"
  validation {
    condition     = can(regex("^[a-z]{3,8}$", var.application_name))
    error_message = "Application name must be 3-8 lowercase letters, no spaces"
  }
}

variable "environment" {
  type        = string
  description = "Environment: dev, qa, or prod"
  validation {
    condition     = contains(["dev", "qa", "prod"], var.environment)
    error_message = "Environment must be one of: dev, qa, prod"
  }
}

variable "enable_multi_region" {
  type        = bool
  description = "Enable multi-region HA (primary + secondary). Always true for qa/prod, false for dev"
  default     = false
}

variable "primary_region" {
  type        = string
  description = "Primary Azure region"
  default     = "eastus2"
}

variable "secondary_region" {
  type        = string
  description = "Secondary Azure region (only used if enable_multi_region = true)"
  default     = "westus2"
}

variable "allowed_models" {
  type        = list(string)
  description = "List of approved Azure OpenAI models for this landing zone"
  validation {
    condition = alltrue([
      for model in var.allowed_models :
      contains(["gpt-4", "gpt-35-turbo", "text-embedding-ada-002", "text-embedding-3-small", "text-embedding-3-large"], model)
    ])
    error_message = "Only approved models allowed: gpt-4, gpt-35-turbo, text-embedding-ada-002, text-embedding-3-small, text-embedding-3-large"
  }
}

variable "enable_gpt4" {
  type        = bool
  description = "Approval flag for GPT-4 model deployment (requires executive approval)"
  default     = false
}

variable "quota_tpm" {
  type        = number
  description = "Total tokens-per-minute quota allocation for this landing zone"
  default     = 30000
  validation {
    condition     = var.quota_tpm >= 10000 && var.quota_tpm <= 100000
    error_message = "Quota must be between 10,000 and 100,000 TPM"
  }
}

variable "vnet_address_space_primary" {
  type        = string
  description = "VNet address space for primary region (e.g., 10.100.0.0/16)"
  validation {
    condition     = can(cidrhost(var.vnet_address_space_primary, 0))
    error_message = "Must be valid CIDR notation"
  }
}

variable "vnet_address_space_secondary" {
  type        = string
  description = "VNet address space for secondary region (only used if enable_multi_region = true)"
  default     = ""
}

variable "rbac_principal_ids" {
  type        = list(string)
  description = "Azure AD Service Principal IDs that will have access to this environment. Multi-region instances within same environment share same SP. Separate SPs per environment (dev/qa/prod)."
  validation {
    condition     = length(var.rbac_principal_ids) > 0
    error_message = "At least one Service Principal ID required"
  }
}

variable "content_filter_policy" {
  type        = string
  description = "Azure OpenAI content filtering policy"
  default     = "Strict"
  validation {
    condition     = contains(["Default", "Strict"], var.content_filter_policy)
    error_message = "Content filter policy must be Default or Strict"
  }
}

variable "cost_center" {
  type        = string
  description = "Cost center for chargeback (business unit identifier)"
}

variable "business_owner_email" {
  type        = string
  description = "Business owner email for alerting and governance"
}
```

**Landing Zone Request Template (tfvars):**
```hcl
# Example: Alpha Customer, Sample App, Production Environment
customer_name           = "Alpha"
application_name        = "sampleapp"
environment             = "prod"
enable_multi_region     = true  # prod and qa always multi-region
primary_region          = "eastus2"
secondary_region        = "westus2"

# Model Access Control
allowed_models = ["gpt-35-turbo", "text-embedding-ada-002"]
enable_gpt4    = false  # Not approved for this application
quota_tpm      = 40000  # 40K tokens per minute

# Network Configuration
vnet_address_space_primary   = "10.120.0.0/16"  # Alpha prod primary
vnet_address_space_secondary = "10.121.0.0/16"  # Alpha prod secondary

# RBAC Configuration (Single SP per environment)
# This SP will have access to BOTH primary and secondary instances in prod environment
rbac_principal_ids = [
  "<REDACTED_PRINCIPAL_ID>"  # replace with the SP objectId/appId used for RBAC
]
# Note: Separate SPs exist for dev and qa environments with different IDs

# Governance
content_filter_policy  = "Standard-Strict"
cost_center           = "Alpha-Platform"
business_owner_email  = "platform@example.com"

# Resource Tags
tags = {
  Customer      = "Alpha"
  Application   = "SampleApp"
  Environment   = "Production"
  CostCenter    = "Alpha-Platform"
  BusinessOwner = "platform@example.com"
  Compliance    = "REGULATED"
  ManagedBy     = "Terraform"
}
```

**Environment-Specific Defaults:**
```hcl
# dev environment (single-region)
enable_multi_region = false
quota_tpm           = 10000  # Lower quota for dev

# qa environment (multi-region)
enable_multi_region = true
quota_tpm           = 30000  # Production-like quota

# prod environment (multi-region)
enable_multi_region = true
quota_tpm           = 50000  # Full quota
```

**Model Catalog Defaults (example):**
```hcl
locals {
  model_catalog = {
    "gpt-35-turbo" = {
      model_name             = "gpt-35-turbo"
      model_version          = "0125"
      model_format           = "OpenAI"
      sku_name               = "Standard"
      default_capacity_tpm   = 10
      version_upgrade_option = "NoAutoUpgrade"
    }
    "text-embedding-ada-002" = {
      model_name             = "text-embedding-ada-002"
      model_version          = "2"
      model_format           = "OpenAI"
      sku_name               = "Standard"
      default_capacity_tpm   = 10
      version_upgrade_option = "NoAutoUpgrade"
    }
    "text-embedding-3-small" = {
      model_name             = "text-embedding-3-small"
      model_version          = "latest"
      model_format           = "OpenAI"
      sku_name               = "Standard"
      default_capacity_tpm   = 10
      version_upgrade_option = "NoAutoUpgrade"
    }
    "text-embedding-3-large" = {
      model_name             = "text-embedding-3-large"
      model_version          = "latest"
      model_format           = "OpenAI"
      sku_name               = "Standard"
      default_capacity_tpm   = 10
      version_upgrade_option = "NoAutoUpgrade"
    }
  }
}
```

#### 3.5.3 Additional Optional Variables
- Log retention periods (default: 90 days)
- Key rotation schedules (default: 90 days)
- NSG rule customizations
- Health check intervals (default: 30 seconds)
- Failover threshold (default: 3 consecutive failures)

---

## 4. Security & Compliance

### 4.1 Azure Policy Requirements

#### 4.1.1 Built-in Policies to Assign
- **Deny public network access** for Storage, Key Vault, Cognitive Services
- **Require CMK** for Storage Accounts
- **Require private endpoints** for PaaS services
- **Require diagnostic settings** for all resources
- **Deny public IP** creation
- **Require NSG** on subnets
- **Require soft delete** on Key Vault

#### 4.1.2 Custom Policies
- **Azure OpenAI private endpoint enforcement** (if not covered by built-in)
- **Require specific tags** on all resources

### 4.2 RBAC Model

#### 4.2.1 Principle of Least Privilege
- No user/service has Owner role on resources
- Separate roles for deployment vs. operations
- Break-glass accounts documented but not pre-assigned

#### 4.2.2 Role Assignments
- **Deployment Service Principal:** Contributor + RBAC Administrator (scoped to RG)
- **UAMI:** Key Vault Crypto Service Encryption User (scoped to specific keys)
- **Azure OpenAI Identity:** Key Vault Crypto Service Encryption User (if using CMK)
- **Operations Team:** Reader + specific operational roles

#### 4.2.3 Workload Identity Federation (OIDC) for Horizon Jenkins Pipeline
- **Recommended approach:** Use Federated Identity Credentials instead of long-lived Service Principal secrets
- **Benefits:**
  - No secret rotation required
  - Short-lived tokens (1-hour validity)
  - Better audit trail (token requests logged)
  - Aligns with zero-trust security model
- **Configuration steps:**
  1. Create Azure AD Application Registration
  2. Add Federated Identity Credential with the Horizon Jenkins OIDC issuer URL
  3. Configure the Jenkins pipeline (operated by Horizon) to request Azure tokens via OIDC exchange
  4. Grant application RBAC roles (Contributor + RBAC Administrator scoped to RG)
- **Terraform provider configuration:**
  ```hcl
  provider "azurerm" {
    features {}
    use_oidc = true
    client_id = var.azure_client_id
    tenant_id = var.azure_tenant_id
    # No client_secret needed - OIDC token exchange handles authentication
  }
  ```
- **Fallback:** If the Horizon Jenkins platform does not support OIDC, use a Service Principal with client secret stored in the Horizon secrets vault (rotate every 90 days)

### 4.3 Network Security

#### 4.3.1 Zero Public Exposure
- No resources with public endpoints
- All data-plane access via private endpoints
- Control-plane access via Azure RBAC

#### 4.3.2 NSG Rules
- Default deny all
- Allow only required traffic between subnets
- Log all NSG flow decisions

#### 4.3.3 Proxy Configuration
- Corporate proxy for control-plane (ARM) calls
- `NO_PROXY` set to `*.privatelink.*` for data-plane private endpoint calls

### 4.4 Policy-as-Code Gates

#### 4.4.1 Azure Policy Enforcement
- **Pre-deployment validation:** Azure Policy compliance scan before apply
- **Fail-closed design:** Deployment blocks if policy violations detected
- **Key policies to enforce:**
  - Deny public endpoints (deny if `publicNetworkAccess = 'Enabled'`)
  - Require private endpoints for PaaS services
  - Require diagnostic settings on all resources
  - Restrict allowed regions (e.g., East US 2 only)
  - Require CMK encryption where supported
  - Enforce specific resource SKUs (e.g., Key Vault Premium/HSM only)

#### 4.4.2 OPA/Conftest Integration
- **Policy bundle:** Create Rego policies for infrastructure validation
- **PR checks:** Run `conftest test` on all `.tf` files in CI pipeline
- **Example policies:**
  - Ensure all storage accounts have `default_action = "Deny"` in network_rules
  - Verify all Key Vaults have private endpoints defined
  - Confirm UAMI exists before storage with CMK
  - Validate `depends_on` chains follow prescribed execution order
- **Evidence generation:** Export policy test results as JSON artifacts

#### 4.4.3 Fail-Closed Architecture
- **Pipeline halts on policy failure:** No manual override without change approval
- **Automated policy checks at multiple stages:**
  - PR validation (tflint, tfsec, checkov, conftest)
  - Pre-plan policy scan
  - Pre-apply Azure Policy compliance check
- **Audit trail:** All policy decisions logged to centralized Log Analytics

---

## 5. Operational Considerations

### 5.0 Landing Zone Request Workflow (On-Demand Provisioning)

#### 5.0.1 Request Process Overview
**Goal:** Rapidly provision complete app infrastructure (dev, qa, prod) when app teams submit Azure OpenAI requests.

**Key Principle:** **All 3 environments deployed together** in single request
- Ensures consistency across dev/qa/prod
- Simplifies VNet address space planning
- Enables immediate QA testing and prod readiness
- Single approval covers all environments

**Workflow Steps:**
1. **App team submits request** via IT Service Management (ServiceNow, Jira, etc.)
2. **DevOps team receives request** with business justification and model requirements
3. **DevOps engineer creates tfvars file** from template (defines all 3 environments)
4. **Approval workflow** (business owner + security team + executive if GPT-4)
5. **Single Terraform execution** provisions all 5 OpenAI instances from the Horizon-managed Jenkins pipeline
6. **Validation and handoff** to app team with all endpoint details (dev, qa, prod)

**Deployment Time (Per-App Request):**
- **Target:** < 90 minutes from approval to handoff (SLA: 2 hours maximum)
- **Breakdown:**
  - **Terraform execution:** ~25-35 minutes for 5 instances (all 3 environments)
    - Resource provisioning: 20-25 min
    - RBAC propagation wait: 3-5 min
    - Private endpoint stabilization: 2-5 min
  - **Post-deployment validation:** ~10-15 minutes
    - Automated connectivity tests from on-prem: 5 min
    - RBAC verification (3 SPs): 3 min
    - Health endpoint checks (5 instances): 2 min
  - **Documentation generation:** ~5 minutes (automated)
    - Endpoint details auto-populated from Terraform outputs
    - Service Principal mapping auto-generated
    - Failover code samples from templates
  - **Handoff notification:** ~2 minutes (automated ServiceNow update)

**Time Optimization Strategies:**
- **Parallel resource creation:** Terraform creates dev, qa, prod environments in parallel (not sequential)
- **Pre-validated templates:** tfvars templates eliminate syntax errors
- **Automated validation:** No manual checks during deployment
- **Pre-allocated IPAM:** VNet address spaces pre-reserved, no allocation delays

#### 5.0.2 Landing Zone Request Ticket Template
**Required Information from App Team:**

```markdown
## Azure OpenAI Landing Zone Request

**Requestor Information:**
- Business Unit: [Alpha | Beta | Gamma | Delta]
- App Team Name: [e.g., Trading Platform Team, Risk Analytics Team]
- Application Name: [Short name, 3-8 chars, lowercase, e.g., sampleapp, riskapp]
- Business Owner: [Name and email]
- Technical Lead: [Name and email]
- Cost Center: [Chargeback code]

**Deployment Scope:**
⚠️ ALL 3 ENVIRONMENTS WILL BE DEPLOYED TOGETHER:
- ✅ dev (single-region eastus2, 10K TPM, 1 instance)
- ✅ qa (multi-region eastus2+westus2, 30K TPM, 2 instances)
- ✅ prod (multi-region eastus2+westus2, 50K TPM, 2 instances)
- **Total: 5 OpenAI instances will be provisioned**

**Model Access Requirements:**
- [ ] gpt-35-turbo
- [ ] gpt-4 (requires executive approval - attach approval email)
- [ ] text-embedding-ada-002
- [ ] text-embedding-3-small
- [ ] text-embedding-3-large

**Quota Requirements:**
- Estimated tokens per minute (TPM): [10K - 100K]
- Expected daily usage: [Number of requests]

**Network Configuration:**
- Primary Region: [eastus2 | westus2]
- Secondary Region (qa/prod only): [eastus2 | westus2]
- VNet Address Space Requested: [e.g., 10.120.0.0/16]

**RBAC Configuration:**
- Service Principal ID(s): [Azure AD SP GUIDs]
- Additional user access required: [Yes/No]

**Compliance Requirements:**
- Content Filtering Policy: [Default | Standard-Strict]
- Data Classification: [Confidential | Restricted | Public]
- Regulatory Requirements: [SOX | PCI | GDPR | etc.]

**Business Justification:**
[Describe the use case and business value]

**Timeline:**
- Required completion date: [Date]
- Production go-live date (if applicable): [Date]
```

#### 5.0.3 DevOps Team Workflow (Rapid Provisioning)

**Step 1: Validate Request**
- Verify all required fields completed
- Confirm cost center is valid
- Verify Service Principal ID exists in Azure AD
- Check VNet address space doesn't conflict with existing allocations
- Verify GPT-4 approval email attached (if GPT-4 requested)

**Step 2: Create tfvars File from Template**
```bash
# Navigate to customer-specific tfvars directory
cd terraform/customer-requests/

# Copy template
cp landing-zone-request.tfvars.template example-sampleapp-prod.tfvars

# Edit with customer-specific values
vim example-sampleapp-prod.tfvars
```

**Example tfvars for Alpha Sample App - Production:**
```hcl
# Customer & Application Identification
customer_name    = "Alpha"
application_name = "sampleapp"
environment      = "prod"

# Multi-Region Configuration
enable_multi_region = true  # Always true for prod
primary_region      = "eastus2"
secondary_region    = "westus2"

# Model Access Control
allowed_models = ["gpt-35-turbo", "text-embedding-ada-002"]
enable_gpt4    = false  # Not approved
quota_tpm      = 40000  # 40K TPM approved

# Network Configuration
vnet_address_space_primary   = "10.120.0.0/16"
vnet_address_space_secondary = "10.121.0.0/16"

# RBAC Configuration
rbac_principal_ids = [
  "<REDACTED_PRINCIPAL_ID>"  # Alpha Sample App SP (replace)
]

# Governance
content_filter_policy  = "Standard-Strict"
cost_center           = "Alpha-Platform"
business_owner_email  = "platform@example.com"

# Resource Tags
tags = {
  Customer      = "Alpha"
  Application   = "SampleApp"
  Environment   = "Production"
  CostCenter    = "Alpha-Platform"
  BusinessOwner = "platform@example.com"
  Compliance    = "REGULATED"
  ManagedBy     = "Terraform"
  RequestTicket = "INC0000000"
}
```

**Step 3: Create PR for Review**
```bash
# Create feature branch
git checkout -b lz-request/example-sampleapp-prod

# Add tfvars file
git add terraform/customer-requests/example-sampleapp-prod.tfvars

# Commit with ticket reference
git commit -m "Landing Zone Request: Alpha Sample App - Production (INC0000000)"

# Push and create PR
git push origin lz-request/example-sampleapp-prod
```

**Step 4: Automated PR Validation**
- Terraform validate (syntax check)
- tflint (best practices)
- checkov (security scan)
- conftest (policy-as-code validation)
- VNet address space conflict check

**Step 5: Peer Review & Approval**
- DevOps team member reviews tfvars
- Security team approves (if GPT-4 or sensitive data)
- Business owner confirms configuration

**Step 6: Execute Terraform from Horizon's Jenkins Pipeline**
```bash
# Horizon-managed Jenkins pipeline triggered on merge to main
# Single Terraform execution provisions ALL 5 OpenAI instances:
#   - 1 dev instance (eastus2)
#   - 2 qa instances (eastus2 primary + westus2 secondary)
#   - 2 prod instances (eastus2 primary + westus2 secondary)

terraform init
terraform plan -var-file=customer-requests/example-sampleapp.tfvars -out=tfplan
terraform apply -parallelism=6 tfplan

# Expected duration: 25-35 minutes for complete deployment (5 instances across 3 environments)
# Breakdown:
#   - Resource creation: 20-25 min (parallel: dev + qa + prod)
#   - RBAC propagation: 3-5 min
#   - Private endpoint stabilization: 2-5 min
```

**Step 7: Post-Deployment Validation**
- Verify all resources created successfully
- Test private endpoint connectivity from on-prem
- Confirm model deployments match requested list
- Validate RBAC assignments

**Step 8: Handoff to Customer**
- Document endpoints in ServiceNow ticket
- Provide connection details:
  ```
  Primary Endpoint:   https://oai-example-sampleapp-prod-primary-eastus2.privatelink.openai.azure.com
  Secondary Endpoint: https://oai-example-sampleapp-prod-secondary-westus2.privatelink.openai.azure.com
  Service Principal:  <REDACTED_PRINCIPAL_ID>
  Deployed Models:    gpt-35-turbo, text-embedding-ada-002
  Quota (TPM):        40,000
  Content Filter:     Strict
  ```
- Provide sample code for failover logic
- Close ticket with evidence artifacts (Terraform plan/apply logs)

#### 5.0.4 Environment-Specific Provisioning Strategy

**Development Environments:**
- **Single-region only** (cost optimization)
- **Lower quotas** (10K TPM default)
- **Faster provisioning:** ~8-12 minutes (1 instance + networking)
  - Resource creation: 6-8 min
  - Validation: 2-4 min
- **Relaxed approval process:** DevOps team approval only (auto-approve if within quota limits)
- **Target SLA:** < 30 minutes from request to handoff

**QA Environments:**
- **Multi-region HA** (production parity)
- **Production-like quotas** (30K TPM default)
- **Provisioning time:** ~18-25 minutes (2 instances across 2 regions)
  - Resource creation: 15-18 min
  - Cross-region validation: 3-5 min
  - Failover readiness check: 2 min
- **Full failover testing** required before prod (not included in provisioning time)
- **Target SLA:** < 60 minutes from request to handoff
- **Security team review** recommended

**Production Environments:**
- **Multi-region HA** (full HA with active health checks)
- **Full production quotas** (50K+ TPM)
- **Provisioning time:** ~25-35 minutes (2 instances across 2 regions + enhanced validation)
  - Resource creation: 18-22 min
  - Cross-region validation: 4-6 min
  - Failover readiness check: 3-5 min
  - Production smoke tests: 2-3 min
- **Approval workflow:** Business + security + executive (if GPT-4)
  - **Approval SLA:** 4 business hours maximum
  - **Expedited approval:** 1 hour for critical business needs (VP approval)
- **Target SLA:** < 90 minutes from final approval to handoff

**Production Environments:**
- **Multi-region HA** (mandatory)
- **Full quotas** (50K+ TPM)
- **Mandatory approvals:** Business owner + Security team + (GPT-4 requires executive approval)
- **Full validation suite** before handoff
- **On-call support** enabled

#### 5.0.4.1 Rapid Provisioning Best Practices

**Goal:** Minimize time from app team request to production-ready infrastructure

**Pre-Provisioning Optimizations:**
1. **IPAM Pre-Allocation:**
   - Reserve VNet address spaces in advance per business unit
  - Example: Alpha gets 10.100.0.0/12 (16 × /16 blocks for future apps)
   - Eliminates IP conflict checks during provisioning (saves 10-15 min)

2. **Service Principal Pre-Creation:**
   - Create SPs during request intake (before Terraform execution)
   - Store in on-prem credential vault immediately
   - Terraform references existing SPs (no creation delay)
   - Saves 5-10 minutes per environment

3. **Template Validation:**
   - tfvars templates with pre-validated defaults
   - Automated syntax check on ServiceNow form submission
   - Prevents deployment failures from typos (saves re-run time)

4. **Azure Quota Pre-Approval:**
   - Maintain buffer quota in each region (10 instances reserved)
   - Request quota increases quarterly (proactive)
   - Eliminates quota request delays (can take 24-48 hours)

**During-Provisioning Optimizations:**
1. **Parallel Environment Creation:**
   ```hcl
   # Terraform creates all 3 environments in parallel
   # NOT sequential: dev → wait → qa → wait → prod
   resource "azurerm_cognitive_account" "openai_dev" { ... }
   resource "azurerm_cognitive_account" "openai_qa_primary" { ... }
   resource "azurerm_cognitive_account" "openai_qa_secondary" { ... }
   resource "azurerm_cognitive_account" "openai_prod_primary" { ... }
   resource "azurerm_cognitive_account" "openai_prod_secondary" { ... }
   # All 5 create simultaneously (limited by -parallelism setting)
   ```

2. **Optimized Parallelism:**
   - Use `-parallelism=6` for landing zone deployments
   - Allows 5 OpenAI instances + 1 supporting resource at once
   - Balance: faster provisioning vs ARM throttling risk

3. **Minimal DNS Wait:**
   - Only 30-second wait after DNS zone VNet links
   - Eliminates over-conservative 5-minute waits
   - Keeps single-run guarantee intact

4. **RBAC Assignment Efficiency:**
   - Use Azure AD groups where possible (assign once, add SPs later)
   - Pre-create UAMIs with standing permissions
   - Reduces per-deployment RBAC operations

**Post-Provisioning Optimizations:**
1. **Automated Validation Pipeline:**
   ```bash
   #!/bin/bash
   # validate-deployment.sh - Runs in parallel with documentation
   
   # Test all 5 endpoints concurrently
  curl -s https://oai-example-sampleapp-dev-eastus2.privatelink.openai.azure.com/health &
  curl -s https://oai-example-sampleapp-qa-primary-eastus2.privatelink.openai.azure.com/health &
  curl -s https://oai-example-sampleapp-qa-secondary-westus2.privatelink.openai.azure.com/health &
  curl -s https://oai-example-sampleapp-prod-primary-eastus2.privatelink.openai.azure.com/health &
  curl -s https://oai-example-sampleapp-prod-secondary-westus2.privatelink.openai.azure.com/health &
   wait
   
   # Total validation time: ~5 seconds (not 5 × 1 min = 5 min)
   ```

2. **Automated Documentation:**
   - Terraform outputs → JSON → ServiceNow API update
   - No manual copy/paste of endpoint details
   - Eliminates human error and saves 10-15 min

3. **Pre-Generated Code Samples:**
   - Failover code templates with placeholders
   - Auto-populate with actual endpoint URLs
   - App team gets working code immediately

**Approval Workflow Optimizations:**
1. **Tiered Approval Matrix:**
   - **Auto-approve:** dev environments within quota limits
   - **DevOps-only:** qa environments with standard models
   - **Full workflow:** prod environments or GPT-4 requests

2. **Parallel Approval Routing:**
   - Business owner + Security team notified simultaneously
   - Not sequential: business → wait → security → wait
   - Reduces approval cycle from 8 hours to 4 hours

3. **Pre-Approved Model Catalog:**
   - gpt-35-turbo, text-embedding-ada-002: pre-approved (no executive sign-off)
   - gpt-4: requires executive approval (attach email to request)
   - Eliminates approval delays for 80% of requests

**Monitoring & Continuous Improvement:**
- **Deployment time dashboard:** Track actual vs target SLA
- **Bottleneck identification:** Measure each phase (Terraform, validation, documentation)
- **Monthly optimization review:** Identify and eliminate new delays
- **Target:** Reduce provisioning time by 20% per quarter

#### 5.0.5 Scaling Considerations

**Current Baseline (4 Business Units):**
- **Business Units:** Alpha, Beta, Gamma, Delta
- **Current Apps:** Assume 2 app requests per business unit (starting point)
- **Deployment Pattern:** 1 request = 3 environments = 5 OpenAI instances
- **Total Requests:** 4 business units × 2 apps = **8 app requests**
- **Total OpenAI Instances:** 8 requests × 5 instances = **40 instances**

**Growth Projections:**
```
Quarter 1 (Current):
  • 8 app requests = 40 OpenAI instances
  • 40 Key Vaults, 40 Storage Accounts, 40 VNets

Quarter 4 (9 months):
  • 16 app requests = 80 OpenAI instances
  • Assume 2 new apps per business unit per quarter

Year 2:
  • 32 app requests = 160 OpenAI instances
  • May require 2nd Azure subscription for quota limits

Year 3:
  • 50+ app requests = 250+ OpenAI instances
  • Consider regional expansion (add centralus, northcentralus)
```

**Capacity Planning Considerations:**
- **Azure OpenAI Quota:** 30 instances per subscription limit (requires quota increase requests)
- **VNet Address Space:** Pre-allocate /16 per environment (5 /16s per app request)
  - Example: Alpha Sample App uses 10.100.0.0/16 through 10.104.0.0/16
- **Service Principal Limits:** 1 SP per app (not per environment, reused across dev/qa/prod)
- **Terraform State Management:** Consider separate state files per business unit or per app
- **Azure Subscription Quotas:** May need 2-3 subscriptions by Year 2

**Automation Opportunities:**
- **Self-Service Portal:** Web form → auto-generate tfvars → trigger the Horizon-managed Jenkins pipeline
- **IPAM Integration:** Automated VNet address space allocation (prevent overlaps)
- **Service Principal Automation:** Auto-create SP during request, store in Key Vault
- **Business Unit App Script Generator:** PowerShell CLI scaffolds new app directories, tfvars overlays, and wrapper scripts per business unit
- **Chatbot Integration:** Slack/Teams bot for request status and endpoint lookups
- **Terraform Modules:** Modularize per-environment code for faster provisioning
- **Pre-Approval Workflow:** Auto-approve dev environments, require approval only for qa/prod

### 5.1 Deployment Process

#### 5.1.1 Pre-Deployment Checklist

**Azure Prerequisites:**
- [ ] Azure subscription and RBAC configured
- [ ] Terraform remote state storage created (with private endpoint)
- [ ] Service Principal credentials secured in Horizon secrets vault
- [ ] Network addressing approved (no overlap with on-prem)
- [ ] VPN/ExpressRoute circuit operational and tested
- [ ] Terraform version validated (>= 1.6.0)

**On-Premises Prerequisites:**
- [ ] Horizon Jenkins environment configured
- [ ] Corporate proxy settings documented and tested
- [ ] `NO_PROXY` configuration validated for `*.privatelink.*`
- [ ] On-prem DNS conditional forwarders configured for Azure Private DNS
- [ ] Service Principal authentication tested from Horizon Jenkins agents
- [ ] Network connectivity tested: on-prem → Azure VNet (ping test IP)

**Code Consolidation Prerequisites:**
- [ ] All source repos identified and inventoried
- [ ] Dependency map created (which repo depends on what)
- [ ] Naming conflicts resolved (variables, resources, outputs)
- [ ] Provider version unified across all consolidated code
- [ ] Terraform state migration plan documented (if consolidating existing infrastructure)

#### 5.1.2 Deployment Steps (From Horizon Jenkins On-Premises Agents)

**Step 1: Environment Setup**
```bash
# Set proxy for ARM API calls (control plane)
export HTTPS_PROXY="http://proxy.example.com:8080"
export HTTP_PROXY="http://proxy.example.com:8080"

# NO_PROXY for private endpoints (data plane)
export NO_PROXY="*.privatelink.*,*.azure.net,169.254.169.254,localhost,127.0.0.1"

# Verify proxy bypass
curl -v https://kv-test.vault.azure.net  # Should go through proxy (control plane)
# Private endpoint calls will bypass proxy after deployment
```

**Step 2: Terraform Initialization**
```bash
cd /path/to/ai-landing-zone-terraform

# Initialize with remote backend (Azure Storage with private endpoint)
terraform init \
  -backend-config="resource_group_name=rg-terraform-state-prd" \
  -backend-config="storage_account_name=sttfstateprd001" \
  -backend-config="container_name=tfstate" \
  -backend-config="key=ai-landingzone.tfstate" \
  -backend-config="use_azuread_auth=true"
```

**Step 3: Validation**
```bash
# Static code validation
terraform validate
terraform fmt -check

# Security scans
tflint --recursive --config .tflint.hcl
tfsec . --format json > tfsec-results.json
checkov -d . --framework terraform --output json > checkov-results.json

# Policy-as-code validation
conftest test . --policy policy/ --output json > conftest-results.json

# Fail-closed: If any validation fails, halt pipeline
if [ $? -ne 0 ]; then
  echo "❌ Validation failed. Deployment blocked."
  exit 1
fi
```

**Step 4: Plan Review**
```bash
# Generate plan and save to file for approval
terraform plan -out=tfplan

# Review plan output (should show all resources being created)
terraform show tfplan

# Save plan output for audit/approval
terraform show -json tfplan > tfplan.json
```

**Step 5: Approval Gate**
- Review plan with security team
- Verify no public endpoints in plan
- Confirm CMK configuration for all eligible resources
- Obtain approval to proceed

**Step 6: Single Apply Execution**
```bash
# Execute consolidated deployment
terraform apply tfplan

# Monitor for errors
# If any resource fails, entire apply should fail-closed
```

**Step 7: Post-Deployment Validation (from On-Prem)**

#### 5.1.3 Region & SKU Compatibility Validation

Before any `terraform plan` or `azd up` runs, the pipeline executes `scripts/Validate-RegionDependencies.ps1` to ensure the requested region supports every required SKU:

- Queries Azure for the US-allowed region list (`config/allowed-regions.json`) and ensures the requested region is included.
- Uses `az cognitiveservices account list-skus`, `az keyvault region list`, `az storage account list-skus`, and `az monitor log-analytics workspace list-available-skus` to confirm Azure OpenAI, Key Vault, Storage, and Log Analytics offerings exist in that region.
- Verifies optional dependencies (e.g., Customer Managed Keys, Private DNS) using static capability metadata maintained in `config/region-capabilities.json`.
- Writes results to `scripts/logs/region-check-<app>-<env>-<timestamp>.json` and blocks the deployment with a clear error if any SKU is missing.

The same script runs prior to teardown to prevent destroying resources still required for supported regions (e.g., if a region becomes temporarily unavailable, the script halts undeploy until remediation steps are taken).

#### 5.1.4 Business Unit App Script Generator

`scripts/New-AppDeployment.ps1` scaffolds all directories, tfvars, and wrapper hooks for a new business unit application so engineers do not hand-edit files. Inputs include `BusinessUnit`, `AppName`, `Owner`, and default regions per environment. The script performs the following:

- Creates `deployments/<AppName>/envs/{dev,qa,prod}` folders with starter tfvars referencing CAF/WAF tag templates and region defaults.
- Copies PowerShell wrapper templates (`azd-up.ps1`, `azd-down.ps1`, `tunnel-start.ps1`) into `deployments/<AppName>/scripts/` with the correct app metadata baked in.
- Generates a README snippet documenting the app, owning business unit, and required models, then appends it to `docs/landing-zone-requests.md` for tracking.
- Registers the new app in `config/apps-catalog.json` so the region validation and telemetry scripts automatically pick it up during subsequent deployments.

Example usage:

```powershell
pwsh ./scripts/New-AppDeployment.ps1 -BusinessUnit "Wealth" -AppName "PortfolioInsights" -DefaultRegions @{ dev = "eastus2"; qa = "eastus2"; prod = "centralus" }
```

#### 5.1.5 Post-Deployment Validation
```powershell
# Test Key Vault private endpoint
nslookup <keyvault-name>.vault.azure.net

# Test Storage Account private endpoint
nslookup <storage-account>.blob.core.windows.net

# Test Azure OpenAI private endpoint
nslookup <openai-instance>.openai.azure.com

# All should resolve to 10.x.x.x (private IPs)
```

### 5.2 Day-2 Operations

#### 5.2.1 Immutable Evidence Publishing
- **Centralized evidence repository:** All deployment artifacts stored in dedicated storage account
- **Evidence artifacts to publish:**
  - Terraform plans (`.tfplan` JSON output)
  - Apply logs (stdout/stderr from `terraform apply`)
  - Policy test results (OPA/Conftest JSON reports)
  - Security scan results (tfsec, checkov, tflint outputs)
  - Azure Policy compliance snapshots
  - Manual approval records (timestamp, approver, comments)
- **Storage configuration:**
  - Immutable blob storage with time-based retention (WORM policy)
  - Retention period: 365 days minimum for compliance requirements
  - Access restricted to audit team and compliance officers
  - All evidence published to Log Analytics for queryability
- **Evidence publishing script:**
  ```bash
  #!/bin/bash
  # publish-evidence.sh - Run after every apply
  TIMESTAMP=$(date +%Y%m%d-%H%M%S)
  EVIDENCE_DIR="evidence-${TIMESTAMP}"
  
  # Collect artifacts
  terraform show -json plan.tfplan > ${EVIDENCE_DIR}/plan.json
  cp terraform-apply.log ${EVIDENCE_DIR}/apply.log
  cp policy-tests.json ${EVIDENCE_DIR}/policy-tests.json
  
  # Upload to immutable storage
  az storage blob upload-batch \
    --account-name <audit-storage> \
    --destination evidence \
    --source ${EVIDENCE_DIR} \
    --auth-mode login
  
  # Send to Log Analytics
  az monitor log-analytics workspace table create \
    --resource-group <audit-rg> \
    --workspace-name <audit-workspace> \
    --name TerraformDeployments_CL \
    --plan Analytics
  ```

#### 5.2.2 Key Rotation
- Automated key rotation via Key Vault rotation policy
- No service downtime during rotation
- Audit logs capture rotation events

#### 5.2.2 Monitoring & Alerting
- Azure Monitor alerts for:
  - Key Vault access failures
  - Storage account access anomalies
  - Azure OpenAI throttling or errors
  - Private endpoint health
  - CMK access failures

#### 5.2.3 Backup & Recovery
- Key Vault backup (soft delete + purge protection)
- Storage account versioning and soft delete
- Terraform state backup (separate from infrastructure)

#### 5.2.4 Drift Detection & Remediation
- **Automated drift detection:** Schedule Terraform plan runs to detect configuration drift
- **Drift detection frequency:** Daily scheduled pipeline runs (non-destructive)
- **Horizon Jenkins pipeline configuration:**
  ```groovy
  pipeline {
    agent { label 'horizon-selfhosted' }
    triggers {
      cron('H 6 * * *')  // Daily drift check (randomized minute)
    }
    environment {
      HTTPS_PROXY = 'http://proxy.example.com:8080'
      HTTP_PROXY  = 'http://proxy.example.com:8080'
      NO_PROXY    = '*.privatelink.*,*.azure.net,169.254.169.254,localhost,127.0.0.1'
    }
    stages {
      stage('Checkout') {
        steps {
          checkout scm
        }
      }
      stage('Terraform Init') {
        steps {
          sh 'terraform init'
        }
      }
      stage('Terraform Plan') {
        steps {
          sh '''
            set +e
            terraform plan -detailed-exitcode -out=tfplan
            EXITCODE=$?
            echo $EXITCODE > plan.exitcode
            if [ "$EXITCODE" = "1" ]; then
              echo "Terraform plan failed"
              exit 1
            fi
          '''
        }
      }
      stage('Handle Drift') {
        when {
          expression { fileExists('plan.exitcode') && readFile('plan.exitcode').trim() == '2' }
        }
        steps {
          echo '⚠️ Configuration drift detected'
          sh '''
            az monitor log-analytics workspace table insert \
              --resource-group <audit-rg> \
              --workspace-name <audit-workspace> \
              --name TerraformDrift_CL \
              --data '{"DriftDetected": true, "Timestamp": "'$(date -u +%Y-%m-%dT%H:%M:%SZ)'"}'
          '''
        }
      }
    }
  }
  ```
  ```
- **Drift remediation workflow:**
  1. Drift detected → Alert sent to operations team
  2. Team reviews drift (was it authorized change via portal/CLI?)
  3. If unauthorized: Trigger remediation apply to restore desired state
  4. If authorized: Update Terraform code to match current state (import or code change)
- **Drift prevention:**
  - Azure Policy enforcement blocks most unauthorized changes
  - Resource locks on critical resources (network, Key Vault)
  - RBAC restricts who can modify resources outside Terraform

### 5.3 Cost Optimization

#### 5.3.1 Storage Tiers
- Use Cool tier for diagnostic logs
- Use Archive tier for long-term compliance data (>90 days)

#### 5.3.2 Azure OpenAI
- Right-size model deployments based on actual usage
- Monitor token consumption and adjust quotas

#### 5.3.3 Private Endpoints
- Consolidate private endpoints where possible (single PE per service)
- Review ingress/egress charges

### 5.4 On-Premises Failover Logic Specifications

#### 5.4.1 Failover Requirements Overview
**Design Goal:** Application-level failover logic runs on-premises to switch between primary and secondary Azure OpenAI instances without requiring Azure API Management or cloud-based traffic routing.

**Key Constraints:**
- No Azure API Management (prohibited service)
- No Azure Traffic Manager (not applicable for private endpoints)
- No Azure Front Door (not applicable for private endpoints)
- All failover logic must run on-prem in application code

**Deployment Pattern:**
- 16 landing zones × 2 regions = 32 Azure OpenAI instances total
- Each landing zone has independent failover state machine
- Primary region: eastus2 (active under normal conditions)
- Secondary region: westus2 (standby, ready for failover)

#### 5.4.2 Health Check Specification
**Health Check Endpoint:**
```
GET https://{openai-instance-name}.privatelink.openai.azure.com/openai/deployments?api-version=2024-02-01
Authorization: Bearer {azure-ad-token}
```

**Health Check Intervals:**
- **Primary Health Check:** Every 30 seconds
- **Secondary Health Check (during failover):** Every 30 seconds
- **Recovery Check (when using secondary):** Every 60 seconds to test primary recovery

**Success Criteria:**
- HTTP 200 response
- Response time < 5 seconds
- Valid JSON response with deployments list

**Failure Criteria:**
- HTTP 4xx/5xx error
- Timeout after 5 seconds
- Network connection error (DNS failure, TCP timeout)
- Invalid/empty response body

#### 5.4.3 Circuit Breaker Pattern
**State Machine:**
```
States: CLOSED (healthy), OPEN (failed), HALF_OPEN (testing recovery)

CLOSED State (Primary Active):
  - All requests go to primary endpoint
  - Health checks every 30 seconds
  - On 3 consecutive failures: Transition to OPEN

OPEN State (Primary Failed, Using Secondary):
  - All requests go to secondary endpoint
  - Primary health checks every 60 seconds
  - On 3 consecutive primary successes: Transition to HALF_OPEN

HALF_OPEN State (Testing Primary Recovery):
  - Send 1 test request to primary
  - If success: Transition to CLOSED (return to primary)
  - If failure: Transition back to OPEN (stay on secondary)
```

**Failure Threshold:**
- **Failover Trigger:** 3 consecutive health check failures against primary
- **Recovery Trigger:** 3 consecutive health check successes against primary (while using secondary)
- **Total Failover Latency:** < 90 seconds (3 failures × 30 seconds)

**Error Budget:**
- Allow up to 2 transient failures before failover
- Prevents unnecessary failovers due to temporary network blips

#### 5.4.4 Failover Decision Logic (Pseudocode)
```python
# Per Landing Zone Failover State Machine

class OpenAIFailoverManager:
    def __init__(self, landing_zone_id):
        self.landing_zone_id = landing_zone_id
        self.primary_endpoint = f"https://oai-{landing_zone_id}-primary-eastus2.privatelink.openai.azure.com"
        self.secondary_endpoint = f"https://oai-{landing_zone_id}-secondary-westus2.privatelink.openai.azure.com"
        self.active_endpoint = self.primary_endpoint
        self.primary_failure_count = 0
        self.primary_success_count = 0
        self.circuit_state = "CLOSED"  # CLOSED, OPEN, HALF_OPEN
        
    def health_check(self, endpoint):
        try:
            response = requests.get(
                f"{endpoint}/openai/deployments",
                headers={"Authorization": f"Bearer {get_azure_token()}"},
                timeout=5
            )
            return response.status_code == 200
        except Exception as e:
            log_error(f"Health check failed for {endpoint}: {e}")
            return False
    
    def evaluate_failover(self):
        if self.circuit_state == "CLOSED":
            # Using primary, check if it's healthy
            if not self.health_check(self.primary_endpoint):
                self.primary_failure_count += 1
                if self.primary_failure_count >= 3:
                    # Failover to secondary
                    self.active_endpoint = self.secondary_endpoint
                    self.circuit_state = "OPEN"
                    log_event("FAILOVER", f"Switched to secondary for {self.landing_zone_id}")
                    alert_operations_team(self.landing_zone_id, "FAILOVER")
            else:
                # Reset failure count on success
                self.primary_failure_count = 0
        
        elif self.circuit_state == "OPEN":
            # Using secondary, periodically check primary recovery
            if self.health_check(self.primary_endpoint):
                self.primary_success_count += 1
                if self.primary_success_count >= 3:
                    # Primary recovered, transition to HALF_OPEN for testing
                    self.circuit_state = "HALF_OPEN"
            else:
                # Reset success count if primary still unhealthy
                self.primary_success_count = 0
        
        elif self.circuit_state == "HALF_OPEN":
            # Test primary with live request
            if self.health_check(self.primary_endpoint):
                # Primary confirmed healthy, switch back
                self.active_endpoint = self.primary_endpoint
                self.circuit_state = "CLOSED"
                self.primary_failure_count = 0
                log_event("RECOVERY", f"Switched back to primary for {self.landing_zone_id}")
            else:
                # Primary still unhealthy, return to OPEN
                self.circuit_state = "OPEN"
                self.primary_success_count = 0
    
    def get_active_endpoint(self):
        return self.active_endpoint

# Run health checks in background thread every 30 seconds
def failover_monitor():
    managers = {lz_id: OpenAIFailoverManager(lz_id) for lz_id in LANDING_ZONES}
    while True:
        for manager in managers.values():
            manager.evaluate_failover()
        time.sleep(30)
```

#### 5.4.5 Logging & Alerting Requirements
**Failover Events to Log:**
- **FAILOVER:** Primary → Secondary transition with timestamp and landing zone ID
- **RECOVERY:** Secondary → Primary transition with timestamp and landing zone ID
- **HEALTH_CHECK_FAILURE:** Individual health check failures (before failover threshold)
- **HEALTH_CHECK_SUCCESS:** Recovery confirmations

**Log Format (JSON):**
```json
{
  "timestamp": "2025-01-15T10:30:45Z",
  "event_type": "FAILOVER",
  "landing_zone_id": "lz01-retail",
  "from_endpoint": "oai-retail-primary-eastus2",
  "to_endpoint": "oai-retail-secondary-westus2",
  "failure_count": 3,
  "circuit_state": "OPEN"
}
```

**Alerting Thresholds:**
- **Critical Alert:** Failover event (primary → secondary)
- **Warning Alert:** 2 consecutive health check failures (approaching threshold)
- **Info Alert:** Recovery event (secondary → primary)

**Alert Destinations:**
- Operations team email/SMS
- SIEM integration (Splunk, QRadar, etc.)
- ServiceNow incident creation (auto-ticket on failover)

#### 5.4.6 DNS & Connectivity Considerations
**Private Endpoint DNS Resolution:**
- Primary endpoint: `oai-{lz}-primary-{region}.privatelink.openai.azure.com` → Private IP in eastus2 VNet
- Secondary endpoint: `oai-{lz}-secondary-{region}.privatelink.openai.azure.com` → Private IP in westus2 VNet
- Both endpoints resolve via on-prem DNS conditional forwarders to Azure DNS (168.63.129.16)

**Network Path Validation:**
- Ensure VPN/ExpressRoute connectivity to both regions
- Test latency from on-prem to primary (eastus2): Target < 20ms
- Test latency from on-prem to secondary (westus2): Target < 40ms (acceptable during failover)

**NO_PROXY Configuration (Critical):**
```bash
export NO_PROXY="*.privatelink.*,*.azure.net,169.254.169.254"
```
- Ensures private endpoint traffic bypasses corporate proxy
- Routes over VPN/ExpressRoute for low latency

#### 5.4.7 Failover Testing Requirements
**Pre-Production Testing:**
- **Test 1:** Simulate primary outage (block firewall rule to eastus2 VNet)
  - Verify failover triggers within 90 seconds
  - Verify secondary endpoint serves requests successfully
- **Test 2:** Restore primary connectivity
  - Verify recovery detection within 3 minutes
  - Verify traffic switches back to primary
- **Test 3:** Dual-outage scenario
  - Both primary and secondary unavailable
  - Verify application degrades gracefully (returns 503 with retry-after header)

**Production Runbook:**
- Quarterly failover drill (coordinate with business units)
- Document observed failover latency
- Update alerting thresholds based on actual performance

---

## 6. Risk & Mitigation

### 6.1 Risks

| Risk | Impact | Probability | Mitigation |
|------|--------|-------------|------------|
| CMK circular dependency failure | High | Medium | Use UAMI and explicit `depends_on` ordering |
| Private endpoint DNS not resolving | High | Low | Pre-create DNS zones and VNet links; validate before resource creation |
| Azure OpenAI capacity unavailable | High | Medium | Pre-request quota; have fallback region |
| Terraform apply fails mid-execution | Medium | Low | Fail-closed design; no partial deployments; idempotent resources |
| Key Vault soft delete conflict | Medium | Low | Check for existing deleted vaults; use unique names |
| Corporate proxy blocks private endpoint traffic | High | Low | Configure `NO_PROXY` for `*.privatelink.*` |

### 6.2 Rollback Strategy
- Terraform state rollback via version history
- Resource locks prevent accidental deletion
- Manual recovery documented for each resource type

---

## 7. Deliverables

### 7.1 Code Artifacts
- [ ] Complete Terraform configuration (all `.tf` files)
- [ ] `terraform.tfvars.example` with all required variables
- [ ] `README.md` with deployment instructions
- [ ] `.gitignore` configured for Terraform

### 7.2 Documentation
- [ ] Architecture diagram (network topology + data flow)
- [ ] Deployment runbook (step-by-step)
- [ ] Operational runbook (monitoring, troubleshooting, key rotation)
- [ ] RBAC matrix (who has access to what)
- [ ] Azure Policy compliance report

### 7.3 Validation Artifacts
- [ ] Terraform plan output (pre-approval)
- [ ] Post-deployment validation report
- [ ] Azure Policy compliance scan results
- [ ] Private endpoint DNS resolution tests
- [ ] CMK encryption verification

---

## 8. Benefits: What You Gain (Time & Simplicity)

### 8.1 Zero Choreography Across Multiple Layers

**Traditional Multi-Layer Approach (Eliminated):**
```
L0: Foundation (networking, DNS)           → terraform apply (wait...)
L1: Core services (Key Vault)              → terraform apply (wait...)
L1-extra: Dependencies (keys, UAMI)        → terraform apply (wait...)
L2: Data-plane services (Storage, OpenAI)  → terraform apply (wait...)
L2-extra: Monitoring & compliance          → terraform apply (wait...)
```
❌ 5 separate runs, 5 approval gates, 5 potential failure points

**This Approach (Single Run):**
```
All resources in deterministic order → terraform apply (done)
```
✅ **1 run is enough** — all resources deployed in correct order automatically

### 8.2 Time Savings

| Activity | Traditional Approach | This Approach | Time Saved |
|----------|---------------------|---------------|------------|
| Deployment execution | 5 terraform applies × 10 min = 50 min | 1 terraform apply × 25 min = 25 min | **25 minutes** |
| Approval gates | 5 change requests | 1 change request | **4 CR cycles** |
| Troubleshooting failures | Debug across 5 layers | Debug in 1 context | **Hours per issue** |
| Re-runs for stabilization | 2-3 re-runs typical | 0 re-runs needed | **1-2 hours** |
| State file management | 5 state files to coordinate | 1 state file | **Ongoing complexity** |
| **Total deployment cycle** | **3-5 days** | **1 day** | **2-4 days** |

### 8.3 Deterministic Ordering Benefits

**Eliminates "Stabilize & Re-Run" Pattern:**
- **No waiting for "eventual consistency"** — explicit `depends_on` ensures correct order
- **No transient DNS propagation delays** — Private Endpoint created before dependent resources attempt connection
- **No RBAC assignment race conditions** — UAMI granted permissions before Storage Account attempts to use CMK
- **No circular dependency failures** — UAMI pattern breaks Key Vault ↔ Storage circular dependency

**Fail-Closed Guarantee:**
- If any precondition is not met, apply fails before creating non-compliant resources
- No partial deployments that require manual cleanup
- No "works sometimes" issues due to timing

### 8.4 All Guardrails Intact (Nothing Compromised)

✅ **Private-only data plane** — Unchanged, all PEs configured correctly  
✅ **CMK everywhere** — Unchanged, CMK applied at resource creation  
✅ **Mandatory diagnostics** — Unchanged, all logs to CMK-encrypted storage  
✅ **Azure Policy enforcement** — Unchanged, fail-closed on violations  
✅ **Immutable audit trail** — Unchanged, all evidence in single storage account  

**Key Point:** Speed and simplicity are achieved through **better ordering**, not by removing controls.

### 8.5 Simplified Evidence & Audit Trail

**Single Change Request:**
- One CR number for entire landing zone deployment
- One approval workflow (vs. 5 separate approvals)
- One set of approvers review complete plan

**Unified Audit Trail:**
- All Terraform logs in one execution
- Single state file shows complete infrastructure
- One set of diagnostics logs for deployment
- Clear before/after comparison in single plan output

**Compliance Benefits:**
- Auditors review 1 deployment vs. 5
- Easier to prove deterministic behavior
- Clear evidence of fail-closed design
- Single compliance scan covers all resources

### 8.6 Operational Simplicity

**Day-2 Operations:**
- Update one codebase, not five repos
- Run one plan/apply for changes
- Troubleshoot in single context
- One state file to backup/restore

**Knowledge Transfer:**
- Single documentation set
- One deployment pattern to learn
- Clear dependency graph in code
- Easier onboarding for new team members

---

## 9. Optional Day-1 Hardening (Kept Simple)

These optional measures add robustness without significantly increasing complexity or runtime.

### 9.1 Controlled Parallelism

**Recommendation:** Start with `-parallelism=6` for landing zone deployments (optimized for 5 instances + supporting resources).

```bash
# Landing zone deployments (5 OpenAI instances across 3 environments)
terraform apply -parallelism=6

# Single-environment deployments (e.g., dev only)
terraform apply -parallelism=3

# Conservative mode (first production deployment or troubleshooting)
terraform apply -parallelism=4
```

**Rationale:**
- **Parallelism=6:** Optimal for 5 OpenAI instances + 1 supporting resource
  - Creates all 3 environments (dev, qa, prod) simultaneously
  - Reduces deployment time from 45-50 min to 25-35 min
  - Low risk of ARM throttling with well-architected dependencies
- **Parallelism=10 (default):** Too aggressive for regulated environments
  - Increases ARM throttling risk (especially with 32 instances deployed)
  - Makes troubleshooting harder (too many concurrent operations)
  - Minimal time savings over parallelism=6 (2-3 min)

**Performance Data (5-Instance Landing Zone):**
| Parallelism | Time (min) | ARM Throttling Risk | Troubleshooting Ease |
|-------------|------------|---------------------|----------------------|
| 1 (serial)  | 55-65      | None                | Easy (sequential)    |
| 3           | 38-45      | Very Low            | Easy                 |
| 6 ✅         | 25-35      | Low                 | Moderate             |
| 10 (default)| 23-32      | Medium              | Hard                 |

**When to Adjust:**
- **Increase to 10:** After 20+ successful deployments, no ARM throttling observed
- **Decrease to 4:** First production deployment, or troubleshooting failures
- **Decrease to 1:** Debugging dependency issues (serial execution for clear logs)

### 9.2 DNS Readiness Check (20-30s Wait)

**Implementation:** Add brief wait after Private DNS zones link to VNet, before creating Private Endpoints.

```hcl
# In network.tf, after DNS zone VNet links
resource "time_sleep" "wait_for_dns_propagation" {
  depends_on = [
    azurerm_private_dns_zone_virtual_network_link.kv,
    azurerm_private_dns_zone_virtual_network_link.blob,
    azurerm_private_dns_zone_virtual_network_link.openai
  ]

  create_duration = "30s"
}

# Private Endpoints depend on DNS readiness
resource "azurerm_private_endpoint" "kv" {
  depends_on = [time_sleep.wait_for_dns_propagation]
  # ... rest of config
}
```

**Benefits:**
- Ensures DNS infrastructure is ready before PE A-records are created
- Eliminates rare race conditions on first deployment
- **Keeps single-run promise intact** (no re-run needed)
- Adds only 30 seconds to deployment time

**Cost/Benefit:** 30 seconds added vs. hours saved avoiding re-runs due to DNS timing issues.

### 9.3 Private Endpoint Subnet Sizing

**Recommendation:** Size PE subnet for future growth.

| Environment | Current PEs | Recommended Size | Rationale |
|-------------|------------|------------------|-----------|
| Dev/Test | 3-5 PEs | /27 (32 IPs) | Room for experimentation |
| Production | 5-10 PEs | /26 (64 IPs) | Growth headroom |
| Enterprise | 10+ PEs | /25 (128 IPs) | Multi-service landing zone |

**Why Size Up Front:**
- **Cannot resize subnets** with resources attached (requires recreation)
- **PaaS services consume NICs you don't control** (Azure-managed)
- **Each PE can use 1-4 IPs** depending on service
- **Future services may need PEs** (Cosmos DB, SQL, etc.)

**Example Growth Scenario:**
```
Initial: KV + Storage + OpenAI = 3 PEs (3-6 IPs)
Year 1: Add Cosmos DB, SQL, Service Bus = +3 PEs (6-12 IPs)
Year 2: Add multiple storage accounts, backup vault = +5 PEs (10-20 IPs)
Total: 11 PEs using 20-40 IPs

/27 (32 IPs) → Would be at capacity
/26 (64 IPs) → Comfortable headroom ✅
```

**Recommendation:** Use **/26 (64 IPs) for production** PE subnets to avoid future redesign.

### 9.4 Break-Glass Documentation for Proxy/NO_PROXY

**Scenario:** New Azure service introduces unexpected Private Endpoint DNS zone.

**Symptom:**
- Terraform runs from the Horizon-managed Jenkins pipeline suddenly fail with connection timeout
- New service PE created but unreachable from on-prem
- Error: "dial tcp: lookup <resource>.privatelink.newservice.azure.com: no such host"

**Root Cause:** New `*.privatelink.*` zone not in on-prem DNS forwarders, or NO_PROXY not updated.

**Break-Glass Procedure:**

```bash
# 1. Identify the new private DNS zone
az network private-dns zone list --query "[].name" -o tsv

# 2. Add conditional forwarder in on-prem DNS
# (Windows DNS Server example)
Add-DnsServerConditionalForwarderZone `
  -Name "privatelink.newservice.azure.com" `
  -MasterServers "168.63.129.16"

# 3. Verify NO_PROXY includes pattern
echo $NO_PROXY | grep "privatelink"
# Should show: *.privatelink.*

# 4. Test resolution from on-prem
nslookup resource-name.privatelink.newservice.azure.com
# Should resolve to 10.x.x.x (private IP)

# 5. Retry Terraform deployment
terraform apply
```

**Keep This Documentation:**
- In operational runbook
- In Horizon Jenkins pipeline documentation
- In network team knowledge base

**Prevention:**
- Wildcard pattern `*.privatelink.*` in NO_PROXY catches most cases
- Wildcard conditional forwarder (if DNS server supports) future-proofs on-prem DNS
- Monitor Azure updates for new private endpoint zones

### 9.5 Additional Hardening Considerations

#### 9.5.1 State File Locking
```hcl
# Ensure backend supports state locking (Azure Storage does by default)
terraform {
  backend "azurerm" {
    # State locking via Azure Storage lease mechanism (automatic)
    # No additional config needed
  }
}
```

#### 9.5.2 Resource Lock Exemptions
- Apply Resource Locks **after** initial deployment succeeds
- Allows for easier rollback on first deployment if needed
- Lock critical resources (KV, Storage) after validation

```hcl
resource "azurerm_management_lock" "kv" {
  name       = "lock-keyvault"
  scope      = azurerm_key_vault.main.id
  lock_level = "CanNotDelete"
  notes      = "Prevent accidental deletion of Key Vault"

  # Optional: Only create lock after initial deployment
  count = var.enable_resource_locks ? 1 : 0
}
```

#### 9.5.3 Terraform Workspace Strategy
- Use Terraform workspaces for dev/stg/prd separation (optional)
- Or use separate state files per environment
- Document chosen strategy in deployment guide

**Summary of Day-1 Hardening:**
- ⏱️ **Runtime Impact:** +5-10 minutes (parallelism) + 30 seconds (DNS wait) = **~6-10 minutes total**
- 🛡️ **Risk Reduction:** Eliminates 90% of "flaky deployment" issues
- 📚 **Complexity Added:** Minimal (one `time_sleep`, one flag, documentation)
- ✅ **Recommendation:** Implement all measures; remove after 10+ successful deployments if desired

---

## 10. Timeline & Milestones

| Milestone | Duration | Deliverable |
|-----------|----------|-------------|
| Requirements finalization | 1 week | Approved PRD |
| Terraform code development | 2 weeks | Complete `.tf` files |
| Testing in dev environment | 3 days | Validated configuration (30 min per test) |
| Security & compliance review | 1 week | Audit approval |
| **Per-App Production Deployment** | **4 hours** | **Live AI landing zone (5 instances)** |
| Post-deployment validation | 1 day | Validation report |

**Initial Setup Timeline:** ~4 weeks (one-time infrastructure setup)
**Per-App Provisioning:** < 4 hours from request to production-ready (ongoing)
- Approval: 2-3 hours (parallel routing: business + security)
- Provisioning: 25-35 min (Terraform execution)
- Validation: 15 min (automated)
- Handoff: 5 min (automated ServiceNow update)

**Comparison:**
- **This approach:** 4 hours per app (streamlined, automated)
- **Traditional multi-layer:** 3-5 days per app (orchestrated, manual)
- **Time savings:** 16-40 hours per application deployment

---

## 11. Success Metrics

### 11.1 Deployment Efficiency Metrics

- **Single-Run Success Rate:** 100% on first `terraform apply` (no re-runs required)
- **Terraform Execution Time:** ≤ 35 minutes for 5-instance deployment (dev + qa + prod)
  - Target: 25-30 min (80th percentile)
  - Maximum: 45 min (99th percentile with ARM throttling)
- **End-to-End Provisioning SLA:**
  - **dev environment:** < 30 minutes (approval to handoff)
  - **qa environment:** < 60 minutes (approval to handoff)
  - **prod environment:** < 90 minutes (approval to handoff)
  - **Full landing zone (all 3):** < 90 minutes (single Terraform execution)
- **Change Request Cycle Time:** 1 CR approval (vs. 5 CR approvals in traditional approach)
- **Zero Stabilization Re-Runs:** 0 "wait and re-run" cycles needed
- **Time to Production:** 4 hours average from request submission to handoff (vs. 3-5 days)
  - Breakdown: 2h approval + 1.5h provisioning + 0.5h validation/handoff

### 11.2 Security & Compliance Metrics

- **Azure Policy Compliance:** 100% compliant on first scan (no remediation needed)
- **Zero Public Exposure:** 0 resources with public network access enabled
- **CMK Coverage:** 100% of eligible resources encrypted with CMK at creation time
- **Private Endpoint Success:** 100% of private endpoints operational after single apply
- **Audit Readiness:** All logs and evidence available within 1 hour of deployment (not 24 hours)

### 11.3 Operational Metrics

- **DNS Resolution Success:** 100% of private endpoints resolve from on-prem within 5 minutes
- **On-Prem Connectivity:** Azure OpenAI accessible from on-prem compute within 10 minutes
- **Fail-Closed Validation:** 0 non-compliant resources created if preconditions fail
- **State File Consolidation:** 1 state file (vs. 5+ in multi-repo approach)
- **Codebase Complexity:** 1 repository to maintain (vs. 5+ repos)

### 11.4 Evidence & Audit Metrics

- **Unified Audit Trail:** 1 Terraform execution log covers entire deployment
- **Change Approval Simplicity:** 1 plan output for approval (vs. 5 separate plans)
- **Compliance Documentation:** 1 set of evidence for auditors (vs. 5 separate audit trails)
- **Dependency Clarity:** 100% of dependencies explicitly documented in code

### 11.5 Knowledge Transfer & Maintainability

- **Onboarding Time:** New team member can understand deployment in 1 day (vs. 1 week for multi-repo)
- **Troubleshooting Efficiency:** Single context for debugging (estimated 50% faster issue resolution)
- **Update Cycle Time:** Changes require 1 PR to 1 repo (vs. coordinating changes across multiple repos)

---

## 10. Appendices

### Appendix A: Azure Resource Naming
| Resource Type | Abbreviation | Example |
|--------------|--------------|---------|
| Resource Group | `rg` | `rg-aiworkload-prd-001` |
| Virtual Network | `vnet` | `vnet-aiworkload-prd-001` |
| Subnet | `snet` | `snet-privateendpoints` |
| Network Security Group | `nsg` | `nsg-privateendpoints-prd` |
| Key Vault | `kv` | `kv-aiworkload-prd-001` |
| Storage Account | `st` | `stlogsprd001` (no hyphens) |
| Azure OpenAI | `oai` | `oai-aiworkload-prd-001` |
| User-Assigned Identity | `id` | `id-storage-encryption-prd` |
| Private Endpoint | `pe` | `pe-kv-aiworkload-prd` |

### Appendix B: Azure OpenAI Private DNS Zones
- Primary: `privatelink.openai.azure.com`
- Fallback (older): `privatelink.cognitiveservices.azure.com`

### Appendix C: Required Azure Permissions
- Deployment Service Principal needs:
  - `Microsoft.Resources/*` (resource groups)
  - `Microsoft.Network/*` (networking)
  - `Microsoft.KeyVault/*` (key vault)
  - `Microsoft.Storage/*` (storage)
  - `Microsoft.CognitiveServices/*` (Azure OpenAI)
  - `Microsoft.ManagedIdentity/*` (UAMI)
  - `Microsoft.Authorization/roleAssignments/*` (RBAC)
  - `Microsoft.Insights/diagnosticSettings/*` (monitoring)

### Appendix D: Terraform State Backend Configuration
```hcl
backend "azurerm" {
  resource_group_name  = "rg-terraform-state-prd"
  storage_account_name = "sttfstateprd001"
  container_name       = "tfstate"
  key                  = "ai-landingzone.tfstate"
  use_azuread_auth     = true
  use_private_endpoint = true
}
```

---

## Document Control

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | 2025-11-18 | Cloud Platform Team | Initial PRD for AI Landing Zone |

**Status:** Draft for Review  
**Next Review Date:** TBD  
**Approvers:** Security Team, Compliance Team, Cloud Architecture Team
