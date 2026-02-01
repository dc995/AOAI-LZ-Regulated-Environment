---
applyTo: '**/*'
description: 'Repository-wide git workflow and evidence practices for Copilot agents'
---

## Git Workflow

- Default branch is `main`; use topic branches named `feature/<task-id>-<slug>` or `hotfix/<slug>`.
- Reference Implementation Plan task IDs (e.g., `P2-01`) in commit subjects and PR titles.
- Require pull requests for all non-trivial changes; no direct pushes to `main`.
- Attach evidence of validation (terraform plan output, script test results) in PR descriptions.

## Tooling Reminders

- Run `terraform fmt -recursive` and `terraform validate` before committing infra changes.
- Execute relevant PowerShell scripts with `pwsh -NoProfile` to match CI behavior.
- Keep `docs/implementation-plan.md` status rows in sync when tasks start or complete.
- Update `docs/git-practices.md` if branching or release processes change.

## Security & Compliance

- Do not commit secrets. Store credentials in Azure Key Vault or pipeline secret stores.
- Ensure telemetry logs in `scripts/logs/` are excluded unless scrubbed for sharing.
- Include region validation outputs when changing region allowlists.
