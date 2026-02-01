---
agent: 'agent'
description: 'Quick verification of command execution results - confirms operations completed as intended'
---

# Verify Execution

Verify that the last command or operation completed successfully and achieved the intended outcome.

## Verification Process

1. **Check Exit Status**: Verify the command exited with success (code 0)
2. **Review Output**: Examine stdout/stderr for expected results
3. **Validate State**: Confirm expected changes occurred
4. **Report Findings**: Provide clear pass/fail with evidence

## Quick Checks

### For Git Operations
- Confirm correct branch
- Verify expected files changed
- Check commit message matches intent

### For Terraform Operations
- Verify `terraform fmt` passes
- Confirm `terraform validate` succeeds
- Check state contains expected resources

### For Azure Operations
- Confirm resources exist
- Verify configuration matches specification
- Check connectivity/access

### For File Operations
- Verify files exist at expected locations
- Check content matches requirements
- Validate syntax (YAML, JSON, HCL)

## Output Format

Provide a brief verification report:

```
✅ VERIFIED: [Operation description]
- [Check 1]: Passed
- [Check 2]: Passed

OR

❌ VERIFICATION FAILED: [Operation description]
- [Check 1]: Failed - [reason]
- Remediation: [suggested fix]
```
