---
agent: 'agent'
description: 'Interactive onboarding flow to collect configuration requirements for a new landing zone deployment'
tools:
  - terminalLastCommand
  - changes
  - run
---

# Getting Started with Azure OpenAI Landing Zone

Guide the user through initial configuration for a new deployment.

## Objective

Collect all required information to generate a complete deployment configuration, validating inputs against project constraints.

## Interactive Flow

### Phase 1: Introduction

Welcome the user and explain what we'll collect:

```markdown
🚀 **Welcome to the Azure OpenAI Landing Zone Setup!**

I'll help you configure a secure, compliant deployment. We'll collect:
1. Application identity (name, customer code)
2. Target environments (dev, qa, prod)
3. Azure regions
4. AI models to deploy
5. Network configuration

Let's begin!
```

### Phase 2: Application Identity

Collect and validate:

**Customer Code:**
- Prompt: "What's your organization/customer code? (3-6 lowercase characters)"
- Validation: `^[a-z]{3,6}$`
- Example: `contoso`, `acme`, `fabrik`

**Application Name:**
- Prompt: "What's your application name? (3-12 lowercase characters, no spaces)"
- Validation: `^[a-z][a-z0-9]{2,11}$`
- Example: `chatbot`, `riskbot`, `docai`

### Phase 3: Environment Selection

Present options:

```markdown
Which environments do you need?

1. **Dev only** - Single environment for development/testing (fastest setup)
2. **Dev + QA** - Development and quality assurance
3. **Full (Dev + QA + Prod)** - Complete promotion path with multi-region HA

Recommended for getting started: **Option 1 (Dev only)**
```

Map selection to `enabled_environments`:
- Option 1: `["dev"]`
- Option 2: `["dev", "qa_primary", "qa_secondary"]`
- Option 3: `["dev", "qa_primary", "qa_secondary", "prod_primary", "prod_secondary"]`

### Phase 4: Region Selection

**Read allowed regions from:** `config/allowed-regions.json`

```json
["eastus", "eastus2", "centralus", "westus", "westus2"]
```

**For Dev:**
- Prompt: "Which Azure region for your dev environment?"
- Default: `eastus2`

**For QA/Prod (if selected):**
- Prompt: "Primary region?" (default: `eastus2`)
- Prompt: "Secondary region for HA?" (default: `westus2`)

**Validation:** Region must be in allowed list.

### Phase 5: AI Model Selection

Present available models:

```markdown
Which AI models do you need?

**Chat/Completion Models:**
- [ ] gpt-4o (latest, recommended)
- [ ] gpt-4o-mini (cost-effective)
- [ ] gpt-4-turbo
- [ ] gpt-35-turbo (legacy)

**Embedding Models:**
- [ ] text-embedding-3-small (recommended)
- [ ] text-embedding-3-large
- [ ] text-embedding-ada-002 (legacy)

Default selection: `gpt-4o-mini` + `text-embedding-3-small`
```

### Phase 6: Network Configuration

**On-premises IP Ranges:**
- Prompt: "What IP ranges need access to the landing zone? (CIDR notation)"
- Default: `["10.0.0.0/8"]`
- Example: `["192.168.0.0/16", "10.50.0.0/16"]`

**VNet Configuration:**
- Offer defaults from `terraform/variables.tf` unless user wants custom
- Prompt: "Use default network CIDRs or customize?"

### Phase 7: Demo Mode (Dev Only)

```markdown
**Demo Mode** skips customer-managed key (CMK) setup for faster iteration.

Enable demo mode for dev? (Recommended for initial setup)
- Yes: Faster deployment, no Key Vault prerequisites
- No: Full security controls, requires CMK setup first
```

### Phase 8: Summary and Confirmation

Present collected configuration:

```markdown
## Configuration Summary

| Setting | Value |
|---------|-------|
| Customer Code | `{customer}` |
| Application Name | `{app_name}` |
| Environments | `{enabled_environments}` |
| Dev Region | `{dev_region}` |
| Models | `{allowed_models}` |
| Demo Mode | `{enable_demo_mode}` |
| On-prem Ranges | `{onprem_ip_ranges}` |

Does this look correct? (yes/no)
```

### Phase 9: Handoff

After confirmation, invoke configuration generation:

```markdown
Great! I'll now generate your configuration files.

Use `/configure-environment` with these settings, or I can generate them directly.

**Next steps after generation:**
1. Review generated tfvars in `deployments/{app_name}/tfvars/`
2. Run validation: `/validate-configuration`
3. Deploy: `scripts/azd-plan.ps1 -AppName "{app_name}" -Environment "dev"`
```

## Output Format

Collect responses into a structured object:

```json
{
  "customer": "contoso",
  "app_name": "chatbot",
  "enabled_environments": ["dev"],
  "dev_region": "eastus2",
  "qa_primary_region": "eastus2",
  "qa_secondary_region": "westus2",
  "prod_primary_region": "eastus2",
  "prod_secondary_region": "westus2",
  "allowed_models": {
    "dev": ["gpt-4o-mini", "text-embedding-3-small"]
  },
  "onprem_ip_ranges": ["10.0.0.0/8"],
  "enable_demo_mode": true,
  "enable_resource_locks": false,
  "tags": {
    "project": "chatbot",
    "managed_by": "copilot"
  }
}
```

## Validation Rules

| Field | Rule | Error Message |
|-------|------|---------------|
| customer | `^[a-z]{3,6}$` | "Customer code must be 3-6 lowercase letters" |
| app_name | `^[a-z][a-z0-9]{2,11}$` | "App name must be 3-12 lowercase alphanumeric, starting with letter" |
| regions | in allowed-regions.json | "Region '{region}' not in approved list. Allowed: eastus, eastus2, centralus, westus, westus2" |
| onprem_ip_ranges | valid CIDR | "Invalid CIDR notation: {value}" |

## Error Recovery

If user provides invalid input:
1. Explain the validation error clearly
2. Show the constraint
3. Provide a valid example
4. Re-prompt for the same field

Example:
```markdown
❌ "CONTOSO" is not valid. Customer code must be 3-6 **lowercase** letters.

Examples: `contoso`, `acme`, `fabrik`

Please enter your customer code:
```
