# External Location with Key Vault Integration

This example demonstrates how to create a Databricks storage credential using a Service Principal with secrets stored securely in Azure Key Vault.

## Overview

This configuration:
- Retrieves the Service Principal client secret from Azure Key Vault
- Creates a storage credential using the Service Principal
- Follows security best practices by not storing secrets in code

## Prerequisites

1. Azure Databricks workspace with Unity Catalog enabled
2. Azure Key Vault with the following:
   - Secret named `databricks-sp-secret` containing the SP client secret
   - Appropriate access policies for Terraform to read secrets
3. Azure AD Service Principal with:
   - Storage Blob Data Contributor role on the storage account
4. Terraform >= 1.0.0
5. Required providers: `azurerm`, `databricks`

## Usage

### 1. Set required variables

Create a `terraform.tfvars` file:

```hcl
key_vault_id = "/subscriptions/<subscription-id>/resourceGroups/<rg>/providers/Microsoft.KeyVault/vaults/<vault-name>"
tenant_id    = "<azure-ad-tenant-id>"
client_id    = "<service-principal-app-id>"
```

### 2. Initialize Terraform

```bash
terraform init
```

### 3. Review the execution plan

```bash
terraform plan
```

### 4. Apply the configuration

```bash
terraform apply
```

## Variables

| Name | Description | Type | Required |
|------|-------------|------|----------|
| `key_vault_id` | Azure Key Vault resource ID | string | Yes |
| `tenant_id` | Azure AD tenant ID | string | Yes |
| `client_id` | Service Principal application ID | string | Yes |

## Security Considerations

- **Secret Rotation**: Implement a process to rotate the SP secret in Key Vault
- **Access Policies**: Limit Key Vault access to only necessary identities
- **Audit Logging**: Enable Key Vault diagnostic logging
- **Network Security**: Consider using Private Endpoints for Key Vault

## Clean Up

```bash
terraform destroy
```

## Related Examples

- [external-location-managed-identity](../external-location-managed-identity) - Recommended approach using Managed Identity
- [external-location-service-principal](../external-location-service-principal) - Basic SP approach (not recommended for production)
