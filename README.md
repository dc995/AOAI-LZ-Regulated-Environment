# Azure OpenAI Landing Zone for Regulated Industries

> **Disclaimer**: This repository is provided as a reference implementation for educational and demonstration purposes only. It is not an officially supported product and comes with no warranties or guarantees. Use at your own risk. The authors and contributors are not responsible for any issues arising from the use of this code in production environments.

Terraform-based Azure AI landing zone designed for regulated industries requiring strict security controls, private networking, and compliance frameworks. This reference implementation provides dev/qa/prod spokes with consistent topology and security posture.

## Overview

This landing zone deploys a secure, private-only Azure OpenAI infrastructure with:

- **Zero public exposure** - All services use private endpoints
- **Customer-managed keys (CMK)** - Encryption at rest with your keys
- **Multi-environment support** - Dev, QA (primary/secondary), Prod (primary/secondary)
- **Compliance-ready** - Designed for regulated industry requirements
- **Infrastructure as Code** - Fully automated with Terraform

## Quick Links

| Resource | Description |
|----------|-------------|
| [terraform/](terraform/) | Root Terraform configuration |
| [scripts/](scripts/) | PowerShell deployment helpers |
| [docs/](docs/) | Architecture and operational guides |
| [Pipelines/](Pipelines/) | CI/CD pipeline samples (Jenkins) |
| [deployments/](deployments/) | Generated deployment artifacts (per-user) |
| [config/](config/) | Shared configuration (allowed regions) |

## Documentation Index

- [Terraform Architecture](docs/terraform-architecture.md) - Infrastructure design and resource flow
- [Build Guide](BUILD.md) - Local development and deployment instructions
- [AZD Playbook](docs/azd-playbook.md) - Azure Developer CLI workflows
- [Jenkins Pipeline](Pipelines/Jenkins/README.md) - CI/CD setup and operation

## Getting Started

### Prerequisites

- Azure CLI logged in to target subscription
- Terraform CLI >= 1.10.0
- PowerShell 7+
- Network access to Azure endpoints

### Local Development

```powershell
# 1) Generate a local runtime environment script (git-ignored)
pwsh -NoProfile -File .\scripts\New-RuntimeEnv.ps1 -EnvironmentName dev -Customer <customer> -AppName <app>

# 2) Load the runtime configuration
. .\temp\set-runtime-dev.ps1

# 3) Initialize Terraform
terraform -chdir=terraform init

# 4) Plan (dev-only example)
terraform -chdir=terraform plan -out=plan.dev

# 5) Apply after review
terraform -chdir=terraform apply plan.dev
```

### Configuration

Create tfvars per workload under `terraform/envs/` or `terraform/customers/<customer>/<env>.tfvars`:

```hcl
customer    = "contoso"
app_name    = "aiplatform"
dev_region  = "eastus2"

# Network ranges for private endpoint access
onprem_ip_ranges = ["10.0.0.0/8"]

# Models to deploy
allowed_models = {
  dev = ["gpt-4o", "text-embedding-ada-002"]
}

# Optional: limit scope
enabled_environments = ["dev"]
```

## Architecture Highlights

### Security Controls

| Control | Implementation |
|---------|----------------|
| Network isolation | Private endpoints + NSGs deny all except allowed ranges |
| Encryption at rest | CMK via Azure Key Vault (RSA-3072) |
| Identity | User-assigned managed identities per service |
| Monitoring | Log Analytics with diagnostic settings on all resources |
| Access control | RBAC with least-privilege assignments |

### Resource Flow

1. Resource Groups → VNets/Subnets/NSGs → Private DNS Zones
2. User-Assigned Identities → Key Vaults → CMK Keys → Role Assignments
3. Storage Accounts (private, CMK) → Private Endpoints
4. Azure OpenAI (private, CMK) → Private Endpoints → Model Deployments
5. Log Analytics → Diagnostic Settings → Resource Locks (optional)

## File Structure

```
├── terraform/              # Infrastructure as Code
│   ├── *.tf               # Terraform configurations
│   ├── envs/              # Environment tfvars templates
│   └── customers/         # Customer-specific configurations
├── scripts/               # PowerShell deployment helpers
├── docs/                  # Documentation
├── Pipelines/             # CI/CD samples
│   └── Jenkins/           # Jenkins pipeline configuration
├── deployments/           # Generated artifacts (git-ignored content)
├── config/                # Shared configuration
├── .github/               # GitHub/Copilot configuration
│   ├── agents/            # AI agent definitions
│   └── skills/            # AI skill definitions
├── BUILD.md               # Build and run guide
├── SECURITY.md            # Security policy
└── CHANGELOG.md           # Change history
```

## Security Notice

- Never commit secrets, subscription IDs, or tenant IDs to this repository
- Use environment variables or secure credential stores
- All configuration values should use placeholders in documentation
- See [SECURITY.md](SECURITY.md) for reporting vulnerabilities

## Contributing

1. Create a feature branch from `main`
2. Make changes following the existing patterns
3. Run `terraform fmt` and `terraform validate`
4. Submit a pull request with plan output as evidence

## License

See [LICENSE](LICENSE) for details.
