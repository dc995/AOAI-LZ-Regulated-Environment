# Git Practices for AOAI Landing Zone

Follow these conventions to keep history auditable and aligned with the landing-zone implementation plan.

## Branching

- **main**: protected branch updated via pull requests only.
- **feature/<task-id>-short-title**: use the implementation plan task IDs (e.g., `feature/P2-01-azd-up-script`).
- **hotfix/** branches only when production fixes bypass normal sprint planning.

## Commit Hygiene

- Keep commits scoped to a single concern; reference the Implementation Plan task ID in the subject (e.g., `P2-01: add azd-up telemetry`).
- Run formatters/linters (`terraform fmt`, `pwsh` script analyzer when available) before committing.
- Include validation evidence in commit messages when relevant (e.g., “Validated with `pwsh ./scripts/Validate-RegionDependencies.ps1`”).

## Pull Requests

- Link to the task in `docs/implementation-plan.md` and describe testing performed.
- Require at least one reviewer for infra/code changes; use draft PRs for early feedback.
- Attach key artifacts (`dist/*.tfplan`, telemetry summaries) when they influence the review.

## Version Tags & Releases

- Use semantic tags `v<major>.<minor>.<patch>` after successfully delivering bundles to the platform team.
- Attach release notes summarizing tasks completed, scripts updated, and validation evidence.

## Git Hooks (optional)

Consider adding the following hooks (place in `.githooks/` and configure `core.hooksPath`):

- `pre-commit`: run Terraform fmt/validate and PowerShell `pwsh -Command "Invoke-ScriptAnalyzer"` for scripts.
- `prepare-commit-msg`: auto-insert task IDs based on branch name.

## Copilot Assets

- **Instructions**: `.github/copilot/instructions/50-standard-iac-tools.instructions.md` reinforces wrapper usage, validation guardrails, and state-backup expectations. Read it before touching Terraform or PowerShell wrappers.
- **Prompts**: kick off planning with `.github/prompts/prd-creation.prompt.md` and execution with `.github/prompts/task-execution.prompt.md` so PRDs and task plans stay consistent with the implementation plan.
- **Agents**: select purpose-built reviewers under `.github/agents/` (JenkinsLandingZoneReview, TerraformComplianceGuardian, TunnelValidationGuide) to streamline evidence gathering during Chat sessions.

## Repository Instructions for Copilot

- Add new repository-specific instructions under `.github/copilot/instructions/` as the workflow evolves so Copilot understands tooling (azd, Jenkins, Terraform).
- Keep this `docs/git-practices.md` file up to date whenever branching or release policies change.
