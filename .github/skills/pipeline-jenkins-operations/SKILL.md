---
name: pipeline-jenkins-operations
description: Update and review Jenkins pipeline configuration and environment metadata in this repo. Use when modifying Jenkinsfile or pipeline environment JSON.
---

# Jenkins Pipeline Operations

## When to use
- Changes under Pipelines/Jenkins/.
- Pipeline behavior updates, environment matrix changes, or documentation updates.

## Procedure
1. Review Pipelines/Jenkins/Jenkinsfile for logic changes and stage ordering.
2. Update Pipelines/Jenkins/environments.json and business-units.json as needed.
3. Ensure no secrets or identifiers are hardcoded.
4. Update Pipelines/Jenkins/README.md when behavior changes.
5. Validate that environment names align with allowed regions and deployment scripts.

## Output
- Summarize changes and list impacted environments.
- Call out any new requirements or prerequisites.
