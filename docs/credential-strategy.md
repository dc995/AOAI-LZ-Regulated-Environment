# Credential Strategy for Business Owners (Per Environment)

A prescriptive approach for issuing, storing, and rotating credentials so business owners can access landing-zone resources from on-prem client apps.

## Goals

- Isolate credentials per business unit, per app, per environment (dev/qa/prod).
- Avoid sharing secrets in repos; use auditable issuance and rotation.
- Support on-prem clients while keeping production access least-privilege and time-bound.

## Roles

- **Platform team:** creates service principals (SPNs), certificates, Key Vault entries, access policies, and rotation schedules.
- **Business owner:** receives access to retrieve or reference secrets for their app/environment; uses them in on-prem client apps.

## Principles

- Per-env SPN: one SPN per app per environment (e.g., `spn-<app>-dev`, `spn-<app>-qa`, `spn-<app>-prod`).
- Cert-based auth: prefer certificates over client secrets; 1-year or shorter validity, auto-rotated.
- Least privilege: scope RBAC at RG or resource level per env; no cross-env roles.
- Vault-only storage: store private keys/credentials in the environment Key Vault; never commit to Git or pass in pipeline variables.
- JIT/JEA: grant business owners time-bound access to fetch secrets; log every retrieval.
- Rotation-first: predefined rotation cadence with overlap window; notify owners ahead of cutover.

## Process (per environment)

1) **Create SPN:** `az ad sp create-for-rbac --name spn-<app>-<env> --role <role> --scopes <rg-scope>` (role minimal, e.g., Reader or custom).
2) **Issue certificate:** generate a private key and certificate (or use `az ad sp credential reset --cert`).
3) **Store in Key Vault:** save the PFX/PEM and thumbprint in the env Key Vault (`kv-<app>-<env>`), with tags for owner/app/env/expiry.
4) **Grant secret access:** give business owner group `get/list` on secrets for their app/env; consider PIM for time-bound access.
5) **Distribute reference, not material:** share the Key Vault secret identifier and AAD appId; do not send the key over email/Chat.
6) **Client consumption (on-prem):**
   - Pull cert securely (e.g., via approved secret manager or manual export during an approved window).
   - Acquire tokens using AAD appId + cert to call Azure resources (e.g., storage, OpenAI endpoints) per env.
7) **Rotation:**
   - Add new cert version in Key Vault; keep old active during overlap.
   - Notify owner to update client trust store; then disable old cert after confirmation.
8) **Audit:**
   - Log Key Vault secret retrievals and AAD sign-ins; review periodically.

## Production-Specific Controls

- Require PIM activation or break-glass approval to retrieve prod certs/secrets.
- Shorter cert lifetime (e.g., 6–12 months) and stricter RBAC scope.
- Enforce Conditional Access for admin retrievals (managed device, MFA).

## Optional Enhancements

- **Secret manager bridge:** Sync KV secrets into the enterprise vault (e.g., CyberArk/Thycotic) and give business owners access there instead of direct KV reads.
- **Client credential restrictions:** Use app roles and resource scopes so tokens are limited to specific APIs/resources.
- **Managed identity for in-Azure:** When the client runs in Azure (not on-prem), prefer managed identity over SPN.

## Owner Handoff Checklist

- AppId and Key Vault secret URI(s) per environment.
- RBAC scope details (subscription/RG/resource) and expiration date.
- Rotation schedule and contact for renewals.
- Instructions to acquire tokens using the cert from on-prem client.
