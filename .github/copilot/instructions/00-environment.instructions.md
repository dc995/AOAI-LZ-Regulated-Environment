---
applyTo: '**/*'
description: 'Core execution environment for Copilot work in VS Code on Windows'
---

## Environment Defaults

- Authoring happens in **Visual Studio Code** on **Windows** using the `pwsh.exe` shell.
- Prefer VS Code tasks or built-in tools over ad-hoc shell commands; if a dedicated tool exists (e.g., `terraform fmt`, `tflint`), invoke it directly.
- Store project-specific scripts under `scripts/` and run them via `pwsh -NoProfile` to match CI.
- When instructions require multiple steps, plan them with the Copilot todo list API so work stays auditable.

## Tooling Expectations

- Keep GitHub Copilot agents, prompts, and instructions under `.github/` so they travel with the repo.
- Reference `agents/` modes (e.g., JenkinsLandingZoneReview) when a request maps to a predefined workflow.
- Use ASCII-only edits by default; only include Unicode when the target file already uses it or when required by Azure resource names.

## Evidence & Reporting

- Summaries should highlight findings before context, following GitHub Copilot review guidance.
- Capture command outputs succinctly; reference files/paths instead of pasting long blobs to respect repo history.
- When operating against Azure resources, mention whether operations were simulated locally, run via az CLI, or executed through Terraform.
