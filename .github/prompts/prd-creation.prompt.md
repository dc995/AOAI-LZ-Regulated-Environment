---
agent: 'Plan'
description: 'Create landing zone PRDs aligned with Copilot workflow guidance'
---

# PRD Creation for Landing Zone Features

You are documenting a new feature or automation task for the Azure OpenAI landing zone.

## Process

1. **Summarize** the business need, stakeholder, and success criteria.
2. **Capture constraints** for regulated industries:
   - Zero public exposure
   - CMK-first provisioning
   - Separate tfstate per environment
3. **List functional requirements** grouped by component:
   - Network
   - Identity
   - Data plane
   - Monitoring
   - Automation
4. **Define non-functional requirements**:
   - Compliance
   - Telemetry
   - Disaster recovery
   - Rollout strategy
5. **Break the scope** into implementation-plan tasks with IDs that fit the `Px-yy` style so they can flow directly into `docs/implementation-plan.md`.
6. **Call out validation evidence** the team must attach to PRs:
   - `terraform plan` output
   - `Validate-RegionDependencies` results
   - Tunnel tests

## Output Format

Output the PRD as markdown with sections:

- Overview
- Goals
- Requirements (functional & non-functional)
- Risks
- Task Breakdown
- Validation
