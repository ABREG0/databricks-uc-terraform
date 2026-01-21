# Security Model

## Principles
- Grant at highest safe level
- Avoid table-level grants unless sensitivity requires
- Prefer managed identity over service principals
- No local state secrets

## Terraform Guardrails
- databricks_grants overwrites drift
- Secrets sourced from Key Vault
- Remote state with RBAC + encryption required
