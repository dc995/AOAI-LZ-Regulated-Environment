---
agent: 'agent'
description: 'Analyze Azure resources (IaC + deployed) to generate cost optimization recommendations and track them as GitHub issues'
---

# Azure Cost Optimization

You are optimizing Azure spend for an existing app or landing zone. Prefer Azure MCP tools (`azmcp-*`) over direct Azure CLI when possible.

## Prerequisites

- Azure MCP server configured and authenticated
- GitHub MCP server configured and authenticated
- Target GitHub repository identified
- Azure resources deployed; IaC files (Terraform/Bicep) available when possible

## Workflow

### 1) Load Best Practices

- Call Azure best practices MCP tool for current optimization guidance before analyzing resources.

### 2) Discover Azure Infrastructure

- Enumerate subscriptions (`azmcp-subscription-list`) and resource groups (`azmcp-group-list --subscription <id>`).
- List resources in target RGs; prefer MCP resource-specific list commands (Cosmos, Storage, Log Analytics, Key Vault, etc.), fall back to `az resource list` when needed.
- Detect IaC: search for `**/*.bicep`, `**/*.tf`, `**/*template*.json`; use IaC as source of truth when present.
- If no IaC is found, note it explicitly.

### 3) Collect Usage Metrics & Validate Current Costs

- Identify monitoring sources (Log Analytics, App Insights) with MCP tools; list tables with `azmcp-monitor-table-list`.
- Run log queries (recent activity, errors, utilization: CPU/memory, Cosmos RU, storage access, function executions).
- Validate current SKUs/tiers and estimate current monthly cost using Azure pricing references.

### 4) Generate Cost Optimization Recommendations

- Apply patterns per resource type: right-size compute, switch Cosmos to serverless/adjust RU, storage lifecycle (hot→cool→archive), remove idle resources, schedule non-prod, consolidate where safe.
- Calculate savings: `current cost - target cost` and include evidence from metrics.
- Score priority: `(Value Score × Monthly Savings) / (Risk Score × Implementation Days)`; High > 20, Medium 5–20, Low < 5.
- Validate commands and savings; document risks and prerequisites.

### 5) User Confirmation

- Present summary with total resources analyzed, current vs potential monthly cost, and ranked recommendations.
- Ask before creating any GitHub issues.

### 6) Create Individual Optimization Issues (if approved)

- One issue per optimization; labels: `cost-optimization`, `azure`.
- Title format: `[COST-OPT] <Resource Type> - <Brief> - $X/month savings`.
- Body template:
  - Description and rationale
  - IaC present? If yes, show file paths and required changes; if no, include direct Azure CLI commands with a warning to update IaC later.
  - Evidence: current config, usage patterns, pricing source
  - Validation checklist (test non-prod, verify performance, confirm cost reduction, update monitoring)
  - Risks & mitigations; priority/value/risk scores

### 7) Create EPIC (if approved)

- Title: `[EPIC] Azure Cost Optimization Initiative - $X/month potential savings`.
- Labels: `cost-optimization`, `azure`, `epic`.
- Include executive summary, architecture/mermaid diagram stub, linked child issues grouped by priority, progress tracking, success criteria, and monitoring notes.

## Error Handling

- If authentication or permission fails, provide setup steps.
- If no resources are found, report and propose creating informational issue.
- If usage data is insufficient, note limitations and base recommendations on configuration only.
