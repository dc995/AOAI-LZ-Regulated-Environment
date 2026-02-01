---
applyTo: '**/*'
description: 'Verification workflow guidelines for validating command execution and operation outcomes'
---

# Verification Workflow Guidelines

## Automatic Verification Triggers

After executing commands that modify state, verify the outcome before proceeding:

- Git operations (commit, merge, branch, push)
- Terraform operations (plan, apply, destroy)
- Azure resource operations (create, update, delete)
- File creation or modification
- Script execution

## Verification Checklist by Operation

### Git Operations

After `git commit`:
1. Verify commit exists: `git log -1 --oneline`
2. Check files included: `git show --stat HEAD`
3. Confirm message matches intent

After `git push`:
1. Verify remote updated: `git branch -vv`
2. Check CI/CD triggered if applicable

### Terraform Operations

After `terraform plan`:
1. Review resource changes match intent
2. Check for unexpected deletions or modifications
3. Verify no errors in plan output

After `terraform apply`:
1. Confirm exit code 0
2. Verify resources in state: `terraform state list`
3. Validate Azure resources exist with correct configuration

### File Operations

After creating/editing files:
1. Verify file exists at expected path
2. Check syntax validity (YAML, JSON, HCL, Markdown)
3. Confirm content matches requirements
4. Review for formatting standards compliance

### Script Operations

After running scripts:
1. Check exit code: `$LASTEXITCODE` or `$?`
2. Review output for expected results
3. Verify side effects (files created, resources modified)

## Evidence Requirements

Capture verification evidence for PR descriptions:

- Command output showing success
- State comparisons (before/after)
- Resource existence confirmations
- Configuration validation results

## Failure Handling

When verification fails:

1. **Stop**: Do not proceed with dependent operations
2. **Diagnose**: Identify root cause of failure
3. **Report**: Document what failed and why
4. **Remediate**: Fix the issue or roll back
5. **Re-verify**: Confirm fix resolved the problem

## Integration with Agents and Skills

- Use `@verification` agent for comprehensive validation
- Reference `command-verification` skill for detailed checklists
- Run `verify-execution` prompt for quick ad-hoc checks

## Reporting Format

All verification reports should include:

| Field | Description |
|-------|-------------|
| Operation | What was executed |
| Status | PASSED / PARTIAL / FAILED |
| Checks | List of verification checks run |
| Evidence | Command outputs, state comparisons |
| Discrepancies | Any gaps between intent and outcome |
| Remediation | Steps to fix if failed |
