# Scripts Overview

This folder contains deployment/ops helpers used by the Azure OpenAI landing zone. Use the `azd-*` and validation scripts for day-to-day pipeline runs; treat hard-coded dev utilities as legacy unless you need their exact scenario.

## Key Scripts

| Script | Purpose | Notes |
| --- | --- | --- |
| `azd-plan.ps1` | Runs `terraform plan` with telemetry, state backup, region validation, component targeting, and `TF_VAR_enabled_environments` handling. | Used by Jenkins pipeline `plan` stage. |
| `azd-up.ps1` | Executes `azd provision` with optional component targeting, region validation, Terraform state backup, and enabled environment keys. | Used by Jenkins pipeline deploy stage; supports `dev/qa/prod/all`. |
| `azd-down.ps1` | Runs `azd down` with optional region validation and Terraform state backup before teardown. | Supports `dev/qa/prod/all`. |
| `Validate-RegionDependencies.ps1` | Enforces regions against `config/allowed-regions.json`; can infer regions from tfvars. | Called by `azd-plan`/`azd-up`/`azd-down`. |
| `update-terraform-provider-mirror.ps1` | Downloads provider binaries (default `azurerm`) into a local mirror and optionally runs `terraform init -upgrade`. | Useful for air-gapped or pinned-provider builds. |
| `report-latest.ps1` | Reads the newest telemetry log in `scripts/logs/` and outputs table/JSON. | Use `-AsJson` for machine parsing. |
| `New-AppDeployment.ps1` | Scaffolds a new app under `deployments/<AppName>` with `metadata.yaml` and tfvars templates for dev/qa/prod. | Sets placeholder tags (`business_unit`, `owner`) you must fill. |
| `New-RuntimeEnv.ps1` | Generates an ignored `temp/set-runtime-<env>.ps1` script that exports non-secret runtime variables for Terraform/azd wrappers. | Use this instead of committing per-dev scripts with hard-coded names/IDs. |
| `Set-TerraformAzureSpCreds.ps1` | Sets Terraform `ARM_*` environment variables from service principal credentials (args or JSON) and optionally persists them. | Use for local runs that need SP auth; avoids hand-editing user env vars. |
| `sandbox-deploy/Deploy-Sandbox.ps1` | Flexible multi-environment Terraform/Azd deploy helper with tokenized paths, optional azd env creation, and local state handling. | Long-form script; prefer `azd-*.ps1` for normal pipeline flows. |

## Legacy / Environment-Specific Utilities (evaluate before use)

| Script | Why it may not be needed |
| --- | --- |
| `run-terraform-dev.sample.ps1` | Template for a dev-only helper. Copy to a local script (ignored by git) and customize for your environment if needed. |
| `tmp-import-dev.sample.ps1` | Template for one-off imports. Keep real resource IDs in a local-only copy (ignored by git). |

## Supporting Folders

- `Modules/`: Shared PowerShell modules (e.g., `Telemetry.psm1`) loaded by the `azd-*` scripts. Keep helpers here if they are reused across scripts.
- `logs/`: Telemetry output written by `azd-plan`, `azd-up` (provision), `azd-down`, and other instrumented scripts. Files are `*.log.jsonl`, newest first per env. A sample line looks like:

  ```json
  {"timestamp":"2024-12-01T10:15:30.123Z","command":"terraform plan","component":"terraform","environment":"dev","status":"Success","durationMs":42000,"message":"Plan written to dist/dev-app.tfplan"}
  ```

  Do not commit real run logs; they are ignored by `.gitignore`. Use `report-latest.ps1` (with `-AsJson` if needed) to inspect locally.
- `sandbox-deploy/`: Houses `Deploy-Sandbox.ps1` and supporting assets for one-off or experimental multi-environment deploys. Prefer `azd-*` for pipeline flows; use this when you need templated tfvars/state paths or azd env bootstrapping.
- Bastion tunnel helpers are maintained separately. See your infrastructure team for tunnel script locations.

## Usage Guidance

- Prefer `azd-plan.ps1` and `azd-up.ps1` in CI/CD; they set telemetry, backups, and region guards.
- Keep `businessUnits` in `Pipelines/Jenkins/business-units.json` in sync with Jenkins choices; `BUSINESS_UNIT` is exported to downstream scripts via the pipeline.
- If you remove or refactor the legacy dev scripts, confirm no jobs or docs still reference them.
- For undeploys, `azd-down.ps1` can optionally remove `CanNotDelete` resource-group locks (required if Key Vault/VNet locks are enabled). Use: `-UnlockResourceGroupLocks -UnlockForce`.
- `azd-down.ps1` also auto-repairs common `azd env` terraform arg issues (like a broken `TF_CLI_ARGS_init` line or non-resolving `-var-file` paths). Opt out with `-SkipAzdTerraformArgsRepair`.
- When using any script that relies on Azure auth, ensure `az account show` is scoped to the target subscription/tenant used by the `azd` environment values.

### Setting Terraform Service Principal Credentials (local)

- The subscription id can be provided explicitly (recommended), or omitted and resolved from the current Azure CLI context via `az account show --query id -o tsv`.
- The script validates that all required values are present (and IDs are GUIDs) before setting any `ARM_*` variables.

- Args mode (persists to User env vars by default):
  - `pwsh .\scripts\Set-TerraformAzureSpCreds.ps1 -ClientId <appId> -ClientSecret <password> -TenantId <tenant> -SubscriptionId <subscriptionId>`

- JSON mode (accepts JSON string or a JSON file path):
  - `pwsh .\scripts\Set-TerraformAzureSpCreds.ps1 -Json .\sp.json -SubscriptionIdFromJson <subscriptionId>`

  Example JSON shape (matches `az ad sp create-for-rbac` output variants):

  ```json
  {
    "appId": "<app-guid>",
    "displayName": "terraform-landing-zone-sp",
    "password": "<client-secret>",
    "tenant": "<tenant-guid>"
  }
  ```

- Use `-NoPersist` to set only for the current session.

  Session-only (recommended for samples/tests):
  - Run in the same terminal so `$env:...` updates apply to that session:
    - `.\\scripts\\Set-TerraformAzureSpCreds.ps1 -NoPersist -ClientId <appId> -ClientSecret <password> -TenantId <tenant> -SubscriptionId <subscriptionId>`
  - Avoid `pwsh -File ...` if your goal is to affect the current terminal session (that runs in a separate process).

  Clear credentials:
  - Clear from current session only: `.\\scripts\\Set-TerraformAzureSpCreds.ps1 -Clear -NoPersist`
  - Clear from current session + persisted User scope: `.\\scripts\\Set-TerraformAzureSpCreds.ps1 -Clear`
