# Jenkins Runbook for Regulated Industry Azure Terraform Deployments

This runbook describes the optimal Jenkins implementation for the landing zone, covering secure deployment, business→app→environment tracking, and production operations.

## Goals
- Secure, auditable deployments to Azure using Terraform + azd wrappers.
- Clear traceability across business unit → app → environment.
- Fast feedback with strong guardrails (lint/policy/plan) and controlled applies.

## Pipeline Topology
- **Jenkinsfile** (in `Pipelines/Jenkins/`) drives validation, plan, and provision/teardown via `scripts/azd-*.ps1`.
- **Metadata files:**
  - `Pipelines/Jenkins/business-units.json` — allowed business units exposed as a parameter and passed to wrappers for tagging/telemetry.
  - `Pipelines/Jenkins/environments.json` — maps each env to tfvars path, subscription, credential IDs, and optional `enabledEnvironmentKeys` (e.g., `qa_primary`, `qa_secondary`).
- **Agents:** use `windows-pwsh` (or equivalent) with Terraform, az CLI, PowerShell 7, tflint, checkov, and TF plugin cache (`TF_PLUGIN_CACHE_DIR`) preconfigured.

## Parameters
- `BUSINESS_UNIT`: required; must match `business-units.json`. Exported to wrappers for tagging and telemetry.
- `APP_NAME`: required; app short name propagated to tfvars and tagging.
- `DEPLOY_SEQUENCE`: optional comma-separated envs (e.g., `dev,qa,prod`). Empty = default order from `environments.json`.
- `COMPONENTS`: optional comma-separated components for targeted plans/applies.
- `RUN_VALIDATION_ONLY`: boolean; stops after validation + plan.

## Secure Credential Handling
- Use Jenkins credentials per environment:
  - Service principal (username/password or secret text) → `servicePrincipalCredentialId`.
  - Tenant ID → `tenantCredentialId` or `defaultTenantCredentialId`.
- Scope SPNs least-privilege to the target RG/subscription; avoid broad Owner.
- Do not store secrets in tfvars; wrappers read credentials from Jenkins and Azure CLI context.

## Guardrails (ADR-002)
- Stages: `terraform fmt -check` → `tflint` → `checkov/tfsec` → `terraform plan -detailed-exitcode -out <env>.tfplan` → manual approval → apply.
- Archive artifacts: tfplan, policy reports, logs (`dist/`, `scripts/logs/`).
- Region allowlist: run `scripts/Validate-RegionDependencies.ps1` in CI before plan/apply.

## Performance Practices (ADR-003)
- Cache providers: set `TF_PLUGIN_CACHE_DIR` on agents; preinstall Terraform/az CLI/pwsh/tflint/checkov.
- Plan/apply reuse: apply the saved plan artifact; avoid re-planning.
- Parallelism: tune `-parallelism` (higher for independent resources, lower for PE/DNS-heavy stages).
- Skip unchanged envs: honor `-detailed-exitcode` to short-circuit downstream environments when there is no diff.
- Targeted scope: allow component-based runs for narrow changes; reserve full plans for broad refactors.

## Business → App → Environment Mapping
- `BUSINESS_UNIT` parameter feeds tagging/telemetry in wrappers; ensure tfvars include `business_unit` where required.
- `APP_NAME` parameter maps to tfvars path in `environments.json` (e.g., `deployments/<app>/tfvars/<env>.tfvars`).
- `enabledEnvironmentKeys` lets a single env trigger multiple Terraform instances (e.g., QA primary/secondary) without separate jobs.

## Production Operations
- Use multibranch pipeline tied to main branch; require approvals before production applies.
- Enforce `RUN_VALIDATION_ONLY=true` for dry runs on feature branches; applies only from release/main with approval.
- Capture evidence: publish tfplan, policy reports, wrapper logs, and tunnel/PE validation outputs.
- Rollback/teardown: use `scripts/azd-down.ps1` with the same parameters to destroy scoped components or environments.
- Incident response: rerun `plan -detailed-exitcode` to detect drift; use targeted applies only when fully understood.

## Onboarding a New App
1) Add `APP_NAME` tfvars bundle path to `Pipelines/Jenkins/environments.json` for each environment.
2) Ensure `business-units.json` includes the BU; add if missing.
3) Create Jenkins credentials for each environment’s subscription and map in `environments.json`.
4) Configure job parameters (BUSINESS_UNIT, APP_NAME, DEPLOY_SEQUENCE, COMPONENTS, RUN_VALIDATION_ONLY).
5) Run validation-only first; review artifacts; then approve apply for dev → qa → prod.

## Maintenance Checklist
- Keep `business-units.json` and `environments.json` current with subscriptions/tfvars paths/credential IDs.
- Refresh agent images with current Terraform/az CLI/tflint/checkov and ensure TF plugin cache persists across builds if possible.
- Update ADR references and pipeline docs when guardrails or performance defaults change.
- Periodically verify region allowlist and tagging rules align with CAF/WAF controls.
