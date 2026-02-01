---
applyTo: 'terraform/**|scripts/**/*.ps1'
description: 'Standard IaC tooling contract for Terraform and wrapper scripts'
---

# IaC Tooling Standards

## IaC Toolchain Alignment

- Treat Terraform as the single provisioning engine; `scripts/azd-*.ps1` are wrappers around the same root module.
- Always pin the AzureRM provider version in `terraform/versions.tf` and upgrade via dedicated PRs with plan evidence per environment.
- Prefer `pwsh -NoProfile ./scripts/azd-plan.ps1 --Target <env>` over raw `terraform plan`; wrappers capture telemetry and state backups.

## Validation Guardrails

- Run `terraform fmt -check -recursive` and `terraform validate` before pushing.
- Execute static-analysis suites (`tflint`, `checkov`, `tfsec`) locally or in CI; block merges on findings rated High/Critical.
- Capture `pwsh ./scripts/Validate-RegionDependencies.ps1` output in PRs when region or SKU settings change.

## State & Evidence

- Each environment maintains its own remote state key. Pull a backup with `terraform state pull > state-backups/<env>/<timestamp>.tfstate` before destructive actions.
- Store rendered plans under `dist/` with the naming `tfplan-<app>-<env>-<yyyymmddHHMM>.json` so reviewers can diff.
- Attach telemetry summaries from `scripts/report-latest.ps1` in release notes for traceability.

## Security Posture

- Enforce zero public exposure: Terraform resources must set `public_network_access_enabled = false` (or equivalent deny rules) unless an exemption is documented.
- Require CMK encryption via user-assigned identities at creation time (no post-create CMK swaps).
- Include diagnostic settings + locks for every data-plane resource; use explicit `depends_on` to keep applies fail-closed.

## Collaboration Tips

- When editing Terraform or wrapper scripts, mention the Implementation Plan task ID in branch/commit names.
- Keep `docs/git-practices.md` and this instruction file in sync when workflows evolve; Copilot relies on both for accurate suggestions.
