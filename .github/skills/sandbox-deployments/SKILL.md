---
name: sandbox-deployments
description: Perform sandbox deployment and teardown workflows for this repo using the provided scripts. Use when testing in isolated environments.
compatibility: Requires PowerShell and Azure CLI access.
---

# Sandbox Deployments

## When to use
- Spinning up or tearing down sandbox environments for testing.

## Procedure
1. Confirm required environment variables are set (no secrets in logs).
2. Deploy sandbox:
   - `scripts/sandbox-deploy/Deploy-Sandbox.ps1`
3. Validate deployment outputs and record evidence.
4. Undeploy when finished:
   - `scripts/sandbox-deploy/Undeploy-Sandbox.ps1`

## Guardrails
- Use placeholders for identifiers in documentation.
- Capture outputs without exposing secrets.
