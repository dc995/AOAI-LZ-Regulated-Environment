# Prompts

Local reusable prompts for Copilot in this repo.

## Available Prompts

| Prompt | Description |
|--------|-------------|
| `az-cost-optimize.prompt.md` | Azure cost optimization workflow (MCP-first, IaC-aware, creates optimization issues/epics) |
| `azure-resource-health-diagnose.prompt.md` | Azure resource health assessment, telemetry-driven diagnostics, and remediation planning |
| `prd-creation.prompt.md` | Create landing zone PRDs aligned with workflow guidance |
| `task-execution.prompt.md` | Execute landing zone tasks with structured workflow |
| `verify-execution.prompt.md` | Quick verification of command execution results |

## Usage

- Place new prompt files here with `.prompt.md` extension and YAML front matter (`description`, `agent`).
- Reference this directory from docs (`docs/awesome-copilot-agents.md`, `docs/README.md`) for discoverability.
- Keep prompts aligned with repo tooling (Terraform, azd wrappers, Azure MCP) and avoid hardcoding secrets or tenant-specific values.
