---
name: region-dependency-validation
description: Validate region dependencies for landing zone deployments and interpret results. Use when changing region configurations or before apply.
compatibility: Requires PowerShell and access to allowed region configuration files.
---

# Region Dependency Validation

## When to use
- Before terraform apply or azd up.
- After changes to region settings or allowed regions.

## Procedure
1. Run the validation script:
   - `scripts/Validate-RegionDependencies.ps1`
2. Review output for missing or invalid region dependencies.
3. If failures exist, update configuration or deployment inputs before proceeding.
4. Attach the validation output to PR evidence.

## Expected output handling
- Success: proceed with plan/apply.
- Failure: stop and remediate configuration.

## Notes
- Do not hardcode subscription IDs or tenant IDs.
- Keep evidence logs with the environment name and timestamp.
