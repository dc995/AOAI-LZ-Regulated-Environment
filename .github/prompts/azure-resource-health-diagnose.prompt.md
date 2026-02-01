---
agent: 'agent'
description: 'Assess Azure resource health, diagnose issues from logs/telemetry, and propose remediation with validation'
---

# Azure Resource Health Diagnosis

You are diagnosing a specific Azure resource. Prefer Azure MCP tools (`azmcp-*`) over direct Azure CLI when possible.

## Prerequisites

- Azure MCP server configured and authenticated
- Target Azure resource identified (name plus optional subscription/RG)
- Resource is deployed and emitting telemetry

## Workflow

### 1) Load Best Practices

- Invoke Azure best practices MCP tool for diagnostic guidance.

### 2) Resource Discovery & Identification

- Locate resource: search subscriptions (`azmcp-subscription-list`), groups (`azmcp-group-list`), and resources (prefer MCP list commands, fallback `az resource list --name <resource-name>`).
- If multiple matches, prompt for subscription/RG. Capture type, status, location, tags, dependencies.

### 3) Health Status Assessment

- Check provisioning/operational state, recent deployments/config changes, and current utilization (CPU/memory/storage/throughput).
- Include service-specific indicators:
  - Web/Function Apps: HTTP codes, latency
  - VMs: boot diagnostics, network connectivity
  - Cosmos DB: throttling, RU usage
  - Storage: availability, latency
  - SQL: query performance
  - Key Vault: access patterns
  - Service Bus: DLQ depth

### 4) Log & Telemetry Analysis

- Identify monitoring sources (Log Analytics, App Insights) and relevant tables via `azmcp-monitor-table-list`.
- Run targeted KQL queries:
  - General errors/exceptions (AzureDiagnostics, AppService logs, AzureActivity)
  - Performance (Perf CPU/memory counters)
  - App Insights failed requests/dependencies
  - Database connection/query issues
- Correlate errors with deployments or config changes; flag anomalies and dependency failures.

### 5) Issue Classification & Root Cause

- Categorize severity:
  - **Critical**: availability, data loss, security
  - **High**: performance degradation, intermittent failures
  - **Medium**: warnings, suboptimal configuration
  - **Low**: informational
- Root cause buckets: configuration gaps, resource constraints/throttling, network/firewall, application defects, external dependency failures, security/authentication.
- Assess impact on users/data integrity and recovery objectives.

### 6) Remediation Plan

- **Immediate actions** for critical issues (restore availability, mitigations, escalation).
- **Short-term fixes** (config adjustments, scaling, patches, monitoring/alert improvements).
- **Long-term improvements** (architecture/resilience, preventive measures, documentation/process updates).
- For each action: provide concrete Azure CLI/MCP commands, validation steps, and rollback/monitoring notes.

### 7) User Confirmation & Reporting

- Present summary: resource overview, health status, issues by severity, and remediation plan counts; ask before executing changes.
- If reporting requested, generate Markdown with executive summary, health metrics, issues with root causes/impact, phased remediation with commands, validation checklist, monitoring recommendations, and prevention measures.

## Error Handling

- If resource not found: request precise name/location; list nearby matches.
- If auth/permissions fail: outline required roles and login steps.
- If no logs: suggest enabling diagnostic settings and waiting for data.
- If queries timeout: narrow time windows or split by signal type.
