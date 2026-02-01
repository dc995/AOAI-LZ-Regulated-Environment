# Deployments

This folder contains generated deployment artifacts created when you run the landing zone deployment scripts.

## Purpose

When you deploy the Azure OpenAI landing zone using the provided scripts or CI/CD pipelines, this folder stores:

- **Application metadata** - Configuration files for deployed applications
- **tfvars snapshots** - Environment-specific variable files used during deployment
- **Deployment logs** - Output from provisioning runs (timestamps, component status)
- **Generated configurations** - Any auto-generated configuration required by deployed apps

## Folder Structure

After deployment, you may see structures like:

```
deployments/
├── <app-name>/
│   ├── metadata.yaml      # Application deployment metadata
│   ├── tfvars/
│   │   ├── dev.tfvars     # Dev environment variables
│   │   ├── qa.tfvars      # QA environment variables
│   │   └── prod.tfvars    # Prod environment variables
│   └── outputs/
│       └── <env>-outputs.json  # Terraform outputs per environment
└── sample-app/
    └── ...                # Sample application template
```

## Important Notes

### Git Ignored Content

The **contents** of application deployments are typically git-ignored because:
- They contain environment-specific values (subscription IDs, resource names)
- They are generated uniquely for each user/deployment
- They may include sensitive configuration

Only the `README.md` and sample templates should be committed.

### Creating a New Deployment

1. Copy the sample app structure:
   ```powershell
   Copy-Item -Recurse deployments/sample-app deployments/my-app
   ```

2. Update `metadata.yaml` with your application details

3. Configure tfvars for each environment

4. Run the deployment:
   ```powershell
   pwsh -File scripts/New-AppDeployment.ps1 -AppName my-app
   ```

### Sample Application

A sample application template is provided to demonstrate the expected structure. Use it as a starting point for your own deployments.

## See Also

- [BUILD.md](../BUILD.md) - Build and deployment instructions
- [docs/azd-playbook.md](../docs/azd-playbook.md) - Azure Developer CLI workflows
- [Pipelines/Jenkins/README.md](../Pipelines/Jenkins/README.md) - CI/CD pipeline setup
