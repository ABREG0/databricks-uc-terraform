# External Location with Managed Identity (Recommended)

This example demonstrates the **recommended approach** for creating Databricks external locations using Azure Managed Identity via a Databricks Access Connector.

## Overview

This configuration:
- Creates a storage credential using Azure Managed Identity
- Creates an external location pointing to an ADLS Gen2 container
- Eliminates the need for managing secrets or credentials

## Why Managed Identity?

✅ **No secret management** - No credentials to store, rotate, or secure  
✅ **Automatic token refresh** - Azure handles authentication automatically  
✅ **Best security practice** - Recommended by both Microsoft and Databricks  
✅ **Simplified operations** - Fewer moving parts to manage  

## Prerequisites

1. Azure Databricks workspace with Unity Catalog enabled
2. Databricks Access Connector resource:
   ```hcl
   resource "azurerm_databricks_access_connector" "this" {
     name                = "databricks-access-connector"
     resource_group_name = azurerm_resource_group.this.name
     location            = azurerm_resource_group.this.location
     
     identity {
       type = "SystemAssigned"
     }
   }
   ```
3. ADLS Gen2 storage account with:
   - Hierarchical namespace enabled
   - Storage Blob Data Contributor role assigned to the Access Connector's Managed Identity
4. Terraform >= 1.0.0
5. Required providers: `azurerm`, `databricks`

## Usage

### 1. Ensure Access Connector exists

The Access Connector must be created and have appropriate RBAC permissions on the storage account.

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

## Configuration Details

### Storage Credential

```hcl
resource "databricks_storage_credential" "mi" {
  name = "uc-mi-credential"

  azure_managed_identity {
    access_connector_id = azurerm_databricks_access_connector.this.id
  }
}
```

### External Location

```hcl
resource "databricks_external_location" "raw" {
  name            = "raw"
  credential_name = databricks_storage_credential.mi.id
  url             = "abfss://raw@storageaccount.dfs.core.windows.net/"
}
```

## Variables

Customize by updating the following in your configuration:

| Parameter | Description | Example |
|-----------|-------------|---------|
| Storage account name | Your ADLS Gen2 account | `mystorageaccount` |
| Container name | Container for external location | `raw`, `bronze`, `silver` |

## Clean Up

```bash
terraform destroy
```

## Related Examples

- [external-location-keyvault](../external-location-keyvault) - SP with Key Vault (when MI isn't possible)
- [external-location-service-principal](../external-location-service-principal) - Basic SP approach (not recommended)
