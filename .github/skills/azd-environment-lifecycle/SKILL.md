---
name: azd-environment-lifecycle
description: Run and troubleshoot azd environment workflows for this repo using the provided PowerShell scripts. Use when setting up, planning, deploying, or tearing down environments.
compatibility: Requires PowerShell, Azure Developer CLI (azd), and Azure CLI.
---

# Azd Environment Lifecycle

## When to use
- Setting up or modifying azd environments.
- Planning or deploying infrastructure/application changes.
- Tearing down environments safely.

## Procedure
1. Ensure required environment variables are set in local `.env` or secure shell environment.
2. For setup, use the repo scripts to create runtime/env scaffolding.
3. Use the azd plan script to preview changes before deployment.
4. Use the azd up script to deploy; monitor output and fail fast on missing env vars.
5. Use the azd down script to deprovision.

## Common commands (PowerShell)
- Initialize runtime environment: `scripts/New-RuntimeEnv.ps1`
- Create deployment metadata: `scripts/New-AppDeployment.ps1`
- Plan: `scripts/azd-plan.ps1`
- Deploy: `scripts/azd-up.ps1`
- Destroy: `scripts/azd-down.ps1`

## Guardrails
- Never log or echo secrets.
- Use placeholders in docs/commands.
- Require plan output as evidence before apply.
