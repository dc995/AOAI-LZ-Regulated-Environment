# Security Policy

> **Notice**: This is a reference implementation provided "as-is" without official support or warranty. While we welcome security vulnerability reports, there is no SLA for response or remediation. Please evaluate thoroughly before using in production environments.

## Reporting a Vulnerability

If you discover a security vulnerability in this project, please report it responsibly:

1. **Do not** open a public GitHub issue for security vulnerabilities
2. Email details to the repository maintainers
3. Include steps to reproduce, impact assessment, and any suggested fixes

## Security Design Principles

This landing zone implements security controls for regulated industries:

### Network Security
- **Private endpoints only** - No public IP exposure for Key Vault, Storage, or Azure OpenAI
- **Network Security Groups** - Deny-all default with explicit allow rules for authorized ranges
- **Private DNS zones** - Internal resolution for all private endpoints

### Data Protection
- **Customer-managed keys (CMK)** - RSA-3072 keys in Azure Key Vault
- **Encryption at rest** - All data encrypted with CMK (configurable demo mode for dev)
- **No shared access keys** - OAuth-only authentication for storage

### Identity & Access
- **User-assigned managed identities** - Separate identities per service per environment
- **Least-privilege RBAC** - Minimal role assignments for each identity
- **No service principal secrets in code** - Use managed identity or Azure CLI auth

### Monitoring & Compliance
- **Diagnostic settings** - Logs and metrics sent to Log Analytics
- **CMK-encrypted log storage** - Audit trails protected with customer keys
- **Resource locks** - Optional CanNotDelete locks on critical resources

## Secure Usage Guidelines

### Configuration
- Never commit secrets, API keys, or tokens to this repository
- Use environment variables for sensitive configuration
- Store tfvars with credentials in secure, access-controlled locations

### Development
- Run `terraform plan` and review before any apply
- Use demo mode only in isolated dev environments
- Validate region dependencies before deployment

### Operations
- Rotate CMK keys according to your organization's policy
- Review diagnostic logs for anomalous activity
- Maintain resource locks on production environments

## Compliance Considerations

This reference implementation supports common regulated industry requirements:

| Control Area | Implementation |
|--------------|----------------|
| Data residency | Configurable regions with allowlist enforcement |
| Encryption | CMK with Azure Key Vault |
| Network isolation | Private endpoints, NSGs, no public access |
| Access logging | Diagnostic settings to Log Analytics |
| Change control | Terraform state tracking, CI/CD gating |

Adapt and extend these controls to meet your specific compliance framework requirements.
