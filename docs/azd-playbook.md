# Azure Developer CLI Playbook

This playbook explains how platform engineers use `azd` plus the PowerShell wrappers to deploy, validate, and tear down the Azure OpenAI landing zone.

## Prerequisites

- PowerShell 7.4+
- Azure Developer CLI (`azd`) 1.10+ and Azure CLI 2.66+
- Terraform CLI 1.6.6+
- Network access to your organization’s proxy/VPN if required
- Service principal with contributor rights to the landing-zone subscription
- `AZURE_CONFIG_DIR` configured per organizational guidance so tokens stay scoped to the runner
- Local workstation or runner disk space to store `.terraform-state/` contents (remote tfstate will arrive in a later milestone, so any existing blob containers for state can be deleted)

## Command Matrix

| Scenario | Command |
| --- | --- |
| Deploy selected environment | `pwsh ./scripts/azd-up.ps1 -AppName <app> -Environment dev` |
| Destroy selected environment | `pwsh ./scripts/azd-down.ps1 -AppName <app> -Environment dev` |
| Preview Terraform plan | `pwsh ./scripts/azd-plan.ps1 -AppName <app> -Environment qa -TfVarsPath terraform/envs/qa.tfvars -PlanOutput dist/qa.tfplan` |
| Report latest telemetry | `pwsh ./scripts/report-latest.ps1 -Environment dev` |
| Validate regions only | `pwsh ./scripts/Validate-RegionDependencies.ps1 -AppName <app> -Environment qa -TfVarsPath terraform/envs/qa.tfvars` |
| Scaffold new app catalog entry | `pwsh ./scripts/New-AppDeployment.ps1 -CustomerCode example -AppName sampleapp` |
| Start sandbox tunnel | `pwsh ./scripts/Tunnel/tunnel-start.ps1 -Environment dev -BastionName <bastion-name> -ResourceGroupName <rg-bastion> -TargetResourceId <pe-resource-id>` |
| Stop sandbox tunnel | `pwsh ./scripts/Tunnel/tunnel-stop.ps1 -Environment dev` |
| End-to-end sandbox deploy (prep backend + wrappers) | `pwsh ./scripts/sandbox-deploy/Deploy-Sandbox.ps1 -AppName sampleapp -Environment dev,qa` |

> **Tip:** `Deploy-Sandbox.ps1` accepts comma-separated environment lists (for example, `-Environment dev,qa`) and defaults to deploying `dev`, `qa`, and `prod` when omitted. The wrapper auto-resolves per-environment `tfvars`, state keys, plan outputs, and `.azure/<env>/.env` locations using templates; override any template by providing a custom path with `{environment}` tokens.

## Logging & Evidence

- Telemetry JSON Lines are written to `scripts/logs/<env>-<yyyyMMdd>.log.jsonl` and should be archived per change request.
- Terraform state snapshots live in `state-backups/<env>/` and are created before every plan/up/down run.
- `dist/` holds distributable artifacts such as `terraform-bundle.zip` or plan outputs ready for Jenkins ingestion.

## Operational Notes

1. **Proxy awareness** – Ensure `HTTPS_PROXY`, `HTTP_PROXY`, and `NO_PROXY=*.privatelink.*` are set before running scripts.
2. **State consistency** – If a deployment fails, restore the latest snapshot via `terraform state push` before retrying.
3. **Region guardrails** – Governance will update `config/allowed-regions.json`; wrapper scripts automatically enforce it.
4. **Tunnel validation** – Use the tunnel scripts to confirm private endpoints respond from the workstation before declaring success.
5. **Jenkins parity** – CI jobs must call the same PowerShell wrappers so telemetry remains consistent across local and automated runs.
