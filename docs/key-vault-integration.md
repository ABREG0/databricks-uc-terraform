# Azure Key Vault Integration

Secrets (client secrets) are stored in Azure Key Vault and
retrieved at Terraform runtime.

Pattern:
Key Vault → Terraform data source → Databricks Storage Credential

Secrets never stored in source code.
Rotation is handled externally via Key Vault.
