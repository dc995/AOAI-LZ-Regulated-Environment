# Terraform Tooling and Provider Versions

## Versions required

- Terraform CLI: `>= 1.10.0`
- Providers (from `terraform/versions.tf`):
  - `hashicorp/azurerm` `~> 4.54`
  - `azure/azapi` `~> 2.5`

## Download and install Terraform CLI

1. Install Terraform CLI `>= 1.10.0` (pinned at 1.14.1) via your package manager or download from `https://releases.hashicorp.com/terraform/`.
1. Ensure your PATH resolves to the pinned version (1.14.1 today) and use `terraform version` to verify.
1. Verify:

    ```pwsh
    terraform version
    ```

    Confirm the output matches the pinned version for this repo.

## Provider requirements

- Locked in `terraform/versions.tf` to prevent drift:
  - `azurerm` `~> 4.54`
  - `azapi` `~> 2.5`
- For air-gapped/pinned setups, use `scripts/update-terraform-provider-mirror.ps1` to mirror provider binaries locally and optionally run `terraform init -upgrade` against the mirror.

## Notes for CI/CD and local use

- Jenkins agents must have Terraform `>= 1.10.0` available on PATH.
- Keep your Terraform binary on PATH; the previous `terraformdist/` cache is no longer used.
- Run `terraform init` in `terraform/` after updating the binary or providers to refresh local plugins.

## Why we upgraded Terraform for identity

- We rely on the AzureRM/azapi providers with `use_managed_identity`/ARM OIDC auth in pipelines. Older Terraform builds (before 1.14.x) hit auth reliability issues in this environment. Upgrading to `1.14.1` aligns with provider recommendations and fixes MSI/OIDC edge cases observed in Jenkins.
