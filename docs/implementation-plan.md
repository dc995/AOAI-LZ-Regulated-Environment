# Implementation Plan – Azure OpenAI Landing Zone Automation

This document tracks the end-to-end implementation tasks for the azd-driven landing zone, wrapper scripts, and future test application. Update the status column (✅/🚧/⏳) and notes as work progresses.

## Phase 1 – Repository Scaffolding & Governance

| Task ID | Task | Status | Notes |
| --- | --- | --- | --- |
| P1-01 | Create `scripts/`, `deployments/`, `config/`, and `docs/` substructure aligned with the PRD | ✅ | Directories + PowerShell script skeletons + app catalog stubs committed |
| P1-02 | Add baseline `azure.yaml` plus per-environment overrides (if needed) under `azd/` | ✅ | `azure.yaml` references region allowlist + env scaffolding |
| P1-03 | Add `docs/azd-playbook.md` outline for operations guidance | ✅ | Initial outline with prerequisites + command matrix |

## Phase 2 – PowerShell Wrapper Suite

| Task ID | Task | Status | Notes |
| --- | --- | --- | --- |
| P2-01 | Implement `scripts/azd-up.ps1` with telemetry logging and app/env/region parameters | ⏳ | Must call azd/terraform natively on Windows and emit JSON logs |
| P2-02 | Implement `scripts/azd-down.ps1` mirroring telemetry + pairing with deploy run IDs | ⏳ | Ensures undeploy logs tie back to original deployment |
| P2-03 | Implement `scripts/azd-plan.ps1` for per-environment plan previews | ⏳ | Supports component targeting (`--components openai,monitoring`) |
| P2-04 | Implement `scripts/report-latest.ps1` to summarize telemetry per app/env | ⏳ | Outputs Markdown table + optional JSON export |

## Phase 3 – Validation & Automation Utilities

| Task ID | Task | Status | Notes |
| --- | --- | --- | --- |
| P3-01 | Build `scripts/Validate-RegionDependencies.ps1` to enforce US region/SKU compatibility | ⏳ | Uses Azure CLI + cached capability metadata |
| P3-02 | Build `scripts/New-AppDeployment.ps1` to scaffold new business unit apps | ⏳ | Generates tfvars, wrapper copies, catalog entries |
| P3-03 | Add `scripts/tunnel-start.ps1` and `scripts/tunnel-stop.ps1` for sandbox connectivity | ⏳ | Stores tunnel metadata under `.azd/tunnel/<env>.json` |
| P3-04 | Integrate validation + tunnel checks into wrapper scripts (pre/post hooks) | ⏳ | Fails fast if dependencies missing |

## Phase 4 – Documentation & Compliance

| Task ID | Task | Status | Notes |
| --- | --- | --- | --- |
| P4-01 | Complete `docs/azd-playbook.md` with operations, troubleshooting, and audit steps | ⏳ | Reference telemetry files, tunnel procedures, rollback |
| P4-02 | Update `terraform-optimization-prd.md` to reference implemented scripts & paths | ⏳ | Keep spec synchronized with actual repo state |
| P4-03 | Add onboarding guide for new business unit requests (`docs/landing-zone-requests.md`) | ⏳ | Includes script usage examples |

## Phase 5 – Phase 2 Test Application (Future after Phase 1–4)

| Task ID | Task | Status | Notes |
| --- | --- | --- | --- |
| P5-01 | Scaffold `test-app/` Python project (Microsoft Agent Framework) | ⏳ | Container-ready with local settings |
| P5-02 | Wire test app to tunnel + sandbox OpenAI endpoint | ⏳ | Uses azd environment secrets |
| P5-03 | Provide container build/run instructions + CI hooks | ⏳ | Align with future Jenkins mirror |

## Usage Instructions

1. Update this file whenever tasks start or finish (e.g., change ⏳ to 🚧 while in progress, then ✅ when done) and add short notes.
2. If new requirements emerge, append new tasks under the appropriate phase or add a new phase.
3. Reference Task IDs in commits/PRs so the history ties back to this plan.
