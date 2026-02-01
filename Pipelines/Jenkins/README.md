# Jenkins CI/CD Pipeline

This folder contains the optional Jenkins pipeline assets for deploying the Azure OpenAI landing zone. The core workflow is Terraform-first; Jenkins and azd wrappers are convenience/automation layers. If you are running Terraform directly without Jenkins, follow `terraform/README.md` and skip this folder.

## Files

| File | Purpose |
| --- | --- |
| `Jenkinsfile` | Declarative Jenkins pipeline that runs validation, plan, and deployment stages for the selected environments. |
| `environments.json` | Environment metadata (tfvars path, Azure subscription, Jenkins credential IDs, and `enabledEnvironmentKeys`) consumed by the pipeline. |

## Jenkins Job Setup

1. Create a Multibranch Pipeline (recommended) or Pipeline job in Jenkins.
2. Point the job to this repository and set the Jenkinsfile path to `Pipelines/Jenkins/Jenkinsfile`.
3. Ensure the build agent label referenced in the Jenkinsfile (`windows-pwsh`) is available with Azure CLI, Terraform, PowerShell 7, `tflint`, and `checkov` installed.
4. Create Jenkins credentials:
   - **Service Principal (Username/Password)** per environment for `servicePrincipalCredentialId`.
   - **Tenant ID (Secret Text)** referenced by `tenantCredentialId` or `defaultTenantCredentialId`.
5. Update `Pipelines/Jenkins/environments.json` with the correct tfvars path, subscription ID, and credential IDs for `dev`, `qa`, and `prod` (add more entries if additional environments are introduced).

## Parameters

The pipeline exposes the following parameters so each business-unit app can control its deployments:

- `BUSINESS_UNIT`: Identifier recorded in telemetry. Valid values are synced from `Pipelines/Jenkins/business-units.json` (`Alpha`, `Beta`, `Gamma`, `Delta`) and enforced by the Jenkinsfile fallback list.
- `APP_NAME`: Application short name passed to `scripts/azd-*.ps1`.
- `DEPLOY_SEQUENCE`: Comma-separated environments (e.g., `dev,qa,prod`). Leave blank to use the default order in `environments.json`.
- `COMPONENTS`: Optional comma-separated component names for targeted plans/applies.
- `RUN_VALIDATION_ONLY`: When `true`, the pipeline stops after validation + plan stages without running the provision stage (`scripts/azd-up.ps1`).

### Business Unit Values and Flow

| Value  | Source | Consumed By | Notes |
| --- | --- | --- | --- |
| `Alpha` | `Pipelines/Jenkins/business-units.json` | Jenkins parameter choice sync; exported as `$env:BUSINESS_UNIT` into `scripts/azd-plan.ps1` / `scripts/azd-up.ps1` | Used for tagging/telemetry in downstream infra scripts. |
| `Beta` | `Pipelines/Jenkins/business-units.json` | Jenkins parameter choice sync; exported as `$env:BUSINESS_UNIT` into `scripts/azd-plan.ps1` / `scripts/azd-up.ps1` | Used for tagging/telemetry in downstream infra scripts. |
| `Gamma` | `Pipelines/Jenkins/business-units.json` | Jenkins parameter choice sync; exported as `$env:BUSINESS_UNIT` into `scripts/azd-plan.ps1` / `scripts/azd-up.ps1` | Used for tagging/telemetry in downstream infra scripts. |
| `Delta` | `Pipelines/Jenkins/business-units.json` | Jenkins parameter choice sync; exported as `$env:BUSINESS_UNIT` into `scripts/azd-plan.ps1` / `scripts/azd-up.ps1` | Example in `deployments/<app>/tfvars/dev.tfvars` sets `business_unit = "Delta"`. |

## Updating the Pipeline

- To add a new deployment environment, copy an existing block in `environments.json`, assign the tfvars path and Jenkins credential IDs, and (if needed) add that key to the `order` array. The Jenkinsfile automatically respects the configured order.
- Include an `enabledEnvironmentKeys` array when an environment maps to multiple Terraform instances (for example QA maps to `qa_primary` + `qa_secondary`). The Jenkinsfile forwards those values to the PowerShell wrappers, which export `TF_VAR_enabled_environments` before running Terraform or `azd provision`.
- To change tooling (e.g., add another static analysis step), update the relevant stage in `Pipelines/Jenkins/Jenkinsfile` so the change is versioned alongside the infrastructure code.
- When adding new agents under `.github/agents/` that depend on the pipeline, reference this README so reviewers understand how deployments are orchestrated.

## Guardrails (see ADR-002)

- Required sequence: `terraform fmt -check` → `tflint` → `checkov/tfsec` → `terraform plan -detailed-exitcode -out <env>.tfplan` → manual approval before apply.
- Archive plan files and policy reports as build artifacts; do not auto-apply to production without approval.
- Run region validation (`scripts/Validate-RegionDependencies.ps1`) in CI to enforce the US-region allowlist.

## Design Rationale: Terraform Plan + azd Provision

- Plan with Terraform: The `azd-plan.ps1` stage runs `terraform plan` directly to produce a reviewable plan artifact, allow targeted resources via `-Components`, and capture telemetry/state backups before any apply.
- Deploy/teardown with azd: The `azd-up.ps1` (provision) / `azd-down.ps1` (down) stages keep the higher-level azd lifecycle (env management, app + infra cohesion, secrets handling) while layering in region validation and backups. This avoids re-implementing azd flow in raw Terraform while keeping consistency with app deploy expectations.
- Net effect: reviewers get deterministic Terraform plans; operators keep the azd experience for provisions/teardowns, with telemetry and guardrails preserved.

## Troubleshooting Tips

- Pipeline logs for `pwsh ./scripts/azd-plan.ps1` and `pwsh ./scripts/azd-up.ps1` are stored under `dist/` and `scripts/logs/`. The Jenkinsfile archives these for every run.
- If Azure CLI authentication fails, confirm the Jenkins credential IDs mapped in `environments.json` and verify the service principal has the required RBAC scope for the resource group.
- `tflint`/`checkov` failures should be addressed before re-running the pipeline; they enforce the same guardrails described in `.github/copilot/instructions/50-standard-iac-tools.instructions.md`.
