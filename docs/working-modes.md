# Working Modes for This Repository

Two supported approaches to use this repo:

## 1) Terraform-Only (Core, No Jenkins Required)

- Use Terraform CLI directly from `terraform/`.
- Configure backend to Azure Storage (per ADR-001) and provide env tfvars (e.g., `deployments/<app>/tfvars/<env>.tfvars`).
- Standard flow: `terraform fmt -recursive` → `terraform init -backend-config=...` → `terraform validate` → `terraform plan -var-file=... -out=...` → approval → `terraform apply <plan>`.
- Keep evidence: store tfplan and `terraform show -json` for review; run lint/policy locally (`tflint`, `checkov/tfsec`).
- For targeted changes, use component-specific tfvars or `-target` cautiously; prefer full plans for broad refactors.

## 2) Developer Convenience with Azure Developer CLI (Optional)

- azd is optional and intended for local dev/testing only.
- You may keep azd env files under `.azure/` to manage app/env metadata and invoke wrappers, but Terraform remains the source of truth.
- Typical flow: `azd env set` values → run scripts/wrappers for plan/apply; still ensure Terraform backend points to Azure Storage and use the same tfvars.
- Do not require azd for CI/CD or for end customers; it is a convenience layer for developers.

## CI/CD (Optional Jenkins)

- Jenkins pipeline in `Pipelines/Jenkins/` is provided for automation but not required to build the core.
- If adopting Jenkins, follow ADR-002/003 guardrails (lint/policy/plan, plan reuse, caching) and supply credentials/subscription mappings in `Pipelines/Jenkins/environments.json`.
- If not using Jenkins, stick to the Terraform-only flow above and capture evidence manually.

## Choosing a Mode

- **Core consumption / end customers:** Terraform-only.
- **Local developer convenience:** Terraform + optional azd env management.
- **Enterprise automation:** Terraform-driven CI (Jenkins optional), honoring ADRs for guardrails and performance.
