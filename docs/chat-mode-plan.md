# Copilot Chat Mode Plan

Inspired by the `awesome-copilot-agents` catalog, we can extend this repo with purpose-built chat modes once the workflows stabilize. The table below captures the initial ideas and owners so we can prioritize later.

| Chat Mode | Purpose | Inputs | Outputs | Actions to Implement |
| --- | --- | --- | --- | --- |
| `jenkins-landing-zone.agent.md` | Guide reviewers through Jenkins pipeline runs for azd deployments | Latest telemetry JSON, Jenkins console logs, tfplan artifacts | Review checklist (static checks, approval gates, evidence attachments) | 1) Capture required log locations 2) Draft checklist derived from Jenkins blueprint 3) Publish under `.github/agents/`. |
| `terraform-compliance.agent.md` | Enforce regulated industry Terraform guardrails in chat | Changed `.tf` files, wrapper scripts | Findings grouped by zero-public exposure, CMK, diagnostics | 1) Mirror compliance controls 2) Add question prompts for missing diagnostics 3) Add remediation links. |
| `tunnel-validation.agent.md` | Walk operators through tunnel start/stop validation after deployments | Output from `scripts/Tunnel` commands, nslookup/curl results | Pass/Fail summary for private endpoint connectivity | 1) Document required tests 2) Provide command snippets 3) Wire to telemetry. |

**Update (implemented):** The first three concepts now exist under `.github/agents/` as `JenkinsLandingZoneReview`, `TerraformComplianceGuardian`, and `TunnelValidationGuide`. Future ideas can continue to use the table before implementation.

## Next Steps

1. Finalize required evidence inputs per mode (logs, scripts, env vars).
2. Draft `.chatmode.md` files following the awesome-list metadata format.
3. Update `docs/git-practices.md` to reference the new chat modes once they exist.
