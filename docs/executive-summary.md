# Executive Summary

## What this delivers

- Azure OpenAI landing zone with standardized networking, identity, monitoring, and cost controls.
- Repeatable, code-driven provisioning using Terraform and Azure Developer CLI (azd), orchestrated via Jenkins.
- Per-application configuration (tfvars + metadata) to onboard business workloads consistently.

## How it is operated

- CI/CD: Jenkins pipeline (`Pipelines/Jenkins/Jenkinsfile`) runs Terraform validation/plan and executes `azd provision` for applies; telemetry archived in `scripts/logs/` and `dist/`.
- Infrastructure-as-Code: `terraform/` holds the platform; `scripts/` wraps plan/provision/down with guardrails (region validation, state backups).
- Change control: Plans are reviewable before apply; business unit selection and environment order are parameterized in the pipeline.

## Environments and scope

- Supported environments: dev, QA, prod (extensible via `Pipelines/Jenkins/environments.json`).
- Business units supported today: Alpha, Beta, Gamma, Delta (managed in `Pipelines/Jenkins/business-units.json`).
- Per-app inputs live under `deployments/<app>/tfvars/` with metadata in `deployments/<app>/metadata.yaml`.

## Security & compliance

- Region allowlist enforced (`config/allowed-regions.json` + `Validate-RegionDependencies.ps1`).
- Service principal credentials are required per environment (referenced in `environments.json`); secrets are not stored in repo.
- Telemetry/logs kept locally or in Jenkins artifacts; operational logs are excluded from git via `.gitignore`.

## Current status

- Pipeline uses Terraform for plan and `azd provision` for apply to avoid deprecated flows while retaining azd lifecycle benefits.
- Sample artifacts and legacy dev scripts are segregated/ignored to reduce accidental promotion.

## Owner actions requested

- Confirm business-unit list and environment ordering remain correct for your portfolio.
- Ensure Jenkins credentials (service principals and tenants) stay current for each environment.
- Approve or prioritize any new environments or regions if expansion is expected.
