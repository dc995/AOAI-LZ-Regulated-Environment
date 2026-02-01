# Optimization Opportunities for Regulated Industry Azure Terraform Landing Zone

This summarizes practical optimizations to share with others, aligning with compliance guardrails and this repo's layout.

## Terraform and Azure Hygiene

- Lock Terraform and providers in `terraform/versions.tf`; keep `.terraform.lock.hcl` committed and refreshed on upgrades.
- Use remote backend only; one state per environment/app. Document the mapping (storage account, container, key) and avoid local `.terraform-state` for shared work.
- Keep env-specific values in `deployments/<app>/tfvars/<env>.tfvars`; never store secrets in tfvars—source them from Key Vault or pipeline variables.
- Require `terraform fmt -check`, `tflint`, and `checkov/tfsec` in CI; fail fast on lint/policy violations.
- Require `terraform plan -out` artifacts in PRs and attach `terraform show -json` for reviewer visibility.
- Prefer Azure Verified Modules (AVM) for new resources; document which AVMs to use (networking, Key Vault, OpenAI, monitor) and how to version them.
- Enforce CAF tagging via a shared locals file (business_unit, application_name, data_classification, criticality) and propagate through modules.
- Keep region allowlist (`config/allowed-regions.json`) authoritative; run region validation in wrappers and CI.
- Bake private endpoint/tunnel validation into post-deploy checks; capture curl/nslookup results under `scripts/logs/`.

## Repository Organization and Developer Experience

- Add or maintain `terraform/README.md` to describe workflow (fmt/lint/plan/apply), env layout, backend mapping, and AVM guidance.
- Keep PowerShell wrappers pwsh 7 compatible with `Set-StrictMode -Version Latest` and JSONL logging (timestamp, env, component, status, duration, error).
- Add `.github/prompts/README.md` to list available prompts (cost-optimize, resource-health) and when to use them.
- Provide a `Pipelines/Jenkins/README.md` with expected CI stages: fmt → tflint → checkov/tfsec → plan per env → manual approval → apply; note artifact expectations (tfplan, logs).
- Ensure `.terraform-state/` stays gitignored; keep plan/dist artifacts in already-ignored locations (`dist/`, `terraformdist/`, `state-backups/`).

## Testing and Validation Enhancements

- Standardize validation script (e.g., `scripts/validate-all.ps1`) that runs fmt, tflint, checkov/tfsec, and region validation; use it locally and in CI.
- Add optional `terraform-compliance` or policy-as-code rules to enforce CMK, HTTPS-only, private endpoints, and diagnostic settings.
- Use `terraform plan -detailed-exitcode` in CI to detect drift without auto-apply.
- Capture post-deploy telemetry/log validation (Log Analytics queries, App Insights, PE tunnel checks) and store results under `scripts/logs/`.

## Performance Optimization

- Cache tooling and providers: preinstall Terraform/az CLI/pwsh/tflint/checkov on agents; enable Terraform plugin cache (`TF_PLUGIN_CACHE_DIR`) to avoid repeated downloads.
- Backend + locking: keep state in Azure Storage with locking to reduce retries; avoid local state copies that force re-inits.
- Targeted work: use component scopes or `-target` for narrow changes; split slow domains (DNS links, private endpoints) into callable components to shorten critical path.
- Plan reuse: `plan -out` then `apply` the saved plan; avoid re-planning during apply.
- Parallelism tuning: raise `-parallelism` for independent resources; lower it for PE-heavy/network stages to reduce Azure throttling.
- Refresh strategy: use `-refresh=false` for quick plan when upstream state is stable; `-refresh-only` for fast drift checks.
- Skip unchanged envs: in CI, short-circuit qa/prod when dev shows no diff; store and inspect `-detailed-exitcode` results.
- Reduce churn: avoid unnecessary replaces (names/CIDRs); use `lifecycle` constraints thoughtfully to prevent destructive rebuilds.
- Optimize PE/DNS steps: batch VNet links and zone groups; trim extra `depends_on` that serialize otherwise parallel resources.

## Security and Compliance

- Enforce CMK-first for data services (Key Vault, disks, databases); block public access and mandate private endpoints for sensitive services.
- Use MSI/Azure CLI auth in CI; document required RBAC roles per environment (Reader + Storage Blob Data Contributor for state, Contributor for applies).
- Apply diagnostic settings to critical resources (OpenAI, Key Vault, Storage, Bastion) and route to Log Analytics; verify via policy checks.

## Next Steps

- Publish the chosen decisions as ADRs (see `docs/decisions/`).
- Wire CI to enforce the lint/policy/plan gates and store plan artifacts.
- Add the small READMEs (terraform, pipeline, prompts) for contributor clarity.
- Keep AVM usage and region guardrails updated as Azure guidance evolves.
- See ADR-003 for deployment performance decisions (caching, parallelism, targeted scopes, skip-unchanged envs).

