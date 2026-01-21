# External Location with Service Principal

This example demonstrates how to create a Databricks external location using an Azure AD Service Principal.

## ⚠️ Warning

**This approach is NOT recommended for production environments.**

The Service Principal client secret is passed directly as a variable, which poses security risks:
- Secrets may be logged in Terraform state files
- Secrets may appear in plan outputs
- Manual secret rotation is required

**Recommended alternatives:**
- [Managed Identity](../external-location-managed-identity) - Best practice, no secrets
- [Key Vault Integration](../external-location-keyvault) - Secure secret storage

## Overview

This configuration:
- Creates a storage credential using Service Principal credentials
- Creates an external location pointing to an ADLS Gen2 container
- Requires manual management of the client secret

## Prerequisites

1. Azure Databricks workspace with Unity Catalog enabled
2. Azure AD Service Principal with:
   - Storage Blob Data Contributor role on the storage account
3. ADLS Gen2 storage account with hierarchical namespace enabled
4. Terraform >= 1.0.0
5. Databricks provider configured

## Usage

### 1. Set required variables

Create a `terraform.tfvars` file:

```hcl
tenant_id     = "<azure-ad-tenant-id>"
client_id     = "<service-principal-app-id>"
client_secret = "<service-principal-secret>"  # ⚠️ Sensitive!
```

**Security Note:** Never commit `terraform.tfvars` containing secrets to source control.

### 2. Alternative: Use environment variables

```powershell
$env:TF_VAR_tenant_id = "<azure-ad-tenant-id>"
$env:TF_VAR_client_id = "<service-principal-app-id>"
$env:TF_VAR_client_secret = "<service-principal-secret>"
```

### 3. Initialize Terraform

```bash
terraform init
```

### 4. Review the execution plan

```bash
terraform plan
```

### 5. Apply the configuration

```bash
terraform apply
```

## Variables

| Name | Description | Type | Required | Sensitive |
|------|-------------|------|----------|-----------|
| `tenant_id` | Azure AD tenant ID | string | Yes | No |
| `client_id` | Service Principal application ID | string | Yes | No |
| `client_secret` | Service Principal client secret | string | Yes | **Yes** |

## Security Considerations

If you must use this approach:

1. **State file encryption**: Use remote backend with encryption (Azure Storage, Terraform Cloud)
2. **State file access**: Restrict access to Terraform state files
3. **Secret rotation**: Implement regular secret rotation procedures
4. **gitignore**: Add `*.tfvars` to `.gitignore`
5. **CI/CD**: Use secure secret injection in pipelines

## Clean Up

```bash
terraform destroy
```

## Migration Path

To migrate to Managed Identity:

1. Create Databricks Access Connector
2. Assign RBAC to Access Connector's Managed Identity
3. Create new storage credential with Managed Identity
4. Update external locations to use new credential
5. Remove old Service Principal credential
