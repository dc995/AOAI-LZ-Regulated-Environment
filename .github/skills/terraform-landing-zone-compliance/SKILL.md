---
name: terraform-landing-zone-compliance
description: Review and guide Terraform changes for this landing zone with an emphasis on private access, CMK-at-creation, diagnostic coverage, locks, and deterministic dependency ordering. Use when modifying or reviewing terraform/ in this repo.
---

# Terraform Landing Zone Compliance

## When to use
- Any change in terraform/ or infrastructure-related PowerShell scripts.
- Reviews for networking, key vault, storage, monitoring, OpenAI, or identity resources.

## Goals
- Zero public exposure for services.
- Customer-managed keys (CMK) configured at resource creation.
- Deterministic dependency ordering for provisioning.
- Diagnostics enabled and locks applied.
- Evidence attached (plan output + region dependency validation).

## Procedure
1. Enumerate Terraform changes and identify affected resources.
2. Validate **private access**:
   - Public network access disabled or denied.
   - Private endpoints + private DNS in place.
3. Validate **CMK at creation**:
   - Storage/Key Vault/OpenAI use CMK + UAI during resource creation.
4. Validate **dependency ordering**:
   - Explicit `depends_on` sequencing for RG → VNet → DNS → PE → KV → identities → data plane → monitoring → locks.
5. Validate **diagnostics and locks**:
   - Logs/metrics sent to CMK-encrypted storage.
   - Resource locks present where required.
6. Require **evidence**:
   - Terraform plan output per environment.
   - Validate-RegionDependencies log output.

## Output format
Use a structured review summary:

```
Status: pass | warn | block
Findings:
1. <Issue> – <file>:<line> – remediation
2. ...
Evidence Needed:
- <Item>
Follow-ups:
- <Task>
```

## Notes
- Do not introduce secrets in code or docs.
- Favor minimal, targeted diffs that preserve ordering and naming.
