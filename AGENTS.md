# AI Agent Instructions

This file provides instructions for AI coding assistants (GitHub Copilot, etc.) working with this repository.

## Repository Overview

This is an Azure OpenAI Landing Zone for regulated industries, implementing:
- Terraform-based infrastructure as code
- Private-only networking with CMK encryption
- Multi-environment deployment (dev/qa/prod)
- CI/CD pipelines for automated provisioning

## Code Guidelines

### Terraform

- Follow existing naming conventions in `terraform/locals.tf`
- Use explicit `depends_on` for resource ordering
- Validate all changes with `terraform fmt` and `terraform validate`
- Prefer Azure Verified Modules (AVM) when available
- Document resource purposes in comments

### PowerShell Scripts

- Use `param()` blocks with type declarations
- Include `-ErrorAction Stop` for fail-fast behavior
- Never echo secrets or sensitive values
- Use placeholders in documentation examples

### Documentation

- Keep docs under `docs/` focused and task-oriented
- Use relative links for internal references
- Include code examples from actual repo files
- Run `markdownlint` before committing

## Security Rules

**Critical: Never include in code or documentation:**
- Subscription IDs or tenant IDs
- Resource group names with customer identifiers
- API keys, tokens, or secrets
- Customer-specific variable values

**Always use:**
- Environment variables for configuration
- Placeholders like `<YOUR_SUBSCRIPTION_ID>` in docs
- Generic examples (e.g., `contoso`, `sample-app`)

## File Structure Reference

```
├── terraform/          # Infrastructure as Code
├── scripts/            # PowerShell helpers
├── docs/               # Documentation
├── Pipelines/          # CI/CD samples
├── deployments/        # Generated artifacts (per-user)
├── config/             # Shared configuration
└── .github/
    ├── agents/         # AI agent definitions
    └── skills/         # AI skill definitions
```

## Common Tasks

### Adding a New Environment
1. Update `terraform/variables.tf` with new region variables
2. Add environment block in `terraform/locals.tf`
3. Create tfvars template in `terraform/envs/`
4. Update documentation

### Modifying Network Configuration
1. Review NSG rules in `terraform/network.tf`
2. Update `onprem_ip_ranges` in tfvars
3. Validate private endpoint connectivity
4. Test with `terraform plan` before apply

### Adding a New AI Model
1. Add model to `allowed_models` in tfvars
2. Set version in `model_versions` if needed
3. Run plan to verify deployment configuration
4. Update documentation with model capabilities

## CI/CD Integration

The repository includes Jenkins pipeline samples under `Pipelines/Jenkins/`. When modifying:
- Keep environment metadata in `environments.json`
- Update `business-units.json` for organizational alignment
- Test pipeline changes in dev before promoting
