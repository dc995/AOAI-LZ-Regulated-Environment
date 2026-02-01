# Documentation Index

Primary guides and references for the Azure OpenAI Landing Zone for Regulated Industries.

## Core Documentation

| Document | Description |
|----------|-------------|
| [README](../README.md) | Overview and getting started |
| [BUILD](../BUILD.md) | Build and deployment guide |
| [SECURITY](../SECURITY.md) | Security policy and design |

## Architecture & Design

| Document | Description |
|----------|-------------|
| [Terraform Architecture](terraform-architecture.md) | Infrastructure design and resource flow |
| [Terraform Tooling](terraform-tooling.md) | Tooling versions and requirements |
| [Credential Strategy](credential-strategy.md) | Authentication and identity patterns |
| [Working Modes](working-modes.md) | Terraform-first vs azd/Jenkins workflows |

## Operations

| Document | Description |
|----------|-------------|
| [AZD Playbook](azd-playbook.md) | Azure Developer CLI workflows |
| [Jenkins Runbook](jenkins-runbook.md) | CI/CD pipeline operations |
| [Git Practices](git-practices.md) | Branch and commit conventions |

## Planning & Reference

| Document | Description |
|----------|-------------|
| [Implementation Plan](implementation-plan.md) | Deployment planning guide |
| [Optimization PRD](terraform-optimization-prd.md) | Product requirements |
| [Optimization Opportunities](optimization-opportunities.md) | Performance improvements |

## AI/Copilot Integration

| Resource | Description |
|----------|-------------|
| [AGENTS.md](../AGENTS.md) | AI agent instructions (repo root) |
| [.github/agents/](../.github/agents/) | Agent definitions |
| [.github/skills/](../.github/skills/) | Skill definitions |
| [.github/prompts/](../.github/prompts/) | Reusable prompts (cost optimization, diagnostics, PRD creation) |

## Notes

- `AGENTS.md` remains at repo root because automation expects it there.
- Additional runbooks should be linked here to keep navigation centralized.
- For CI/CD setup, see [Pipelines/Jenkins/README.md](../Pipelines/Jenkins/README.md).
