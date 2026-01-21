# Databricks Unity Catalog Terraform Examples

This directory contains example Terraform configurations demonstrating various Unity Catalog patterns on Azure Databricks.

## Quick Start

### Using the Interactive Script

```powershell
.\run-examples.ps1
```

### Running a Specific Example

```powershell
# Initialize and plan
.\run-examples.ps1 -Example "basic-catalog-schema-table" -Action "init"
.\run-examples.ps1 -Example "basic-catalog-schema-table" -Action "plan"

# Apply changes
.\run-examples.ps1 -Example "basic-catalog-schema-table" -Action "apply"
```

## Available Examples

| Example | Description | Recommended |
|---------|-------------|-------------|
| [basic-catalog-schema-table](./basic-catalog-schema-table) | Configure Unity Catalog grants on catalogs, schemas, and tables | ✅ |
| [external-location-managed-identity](./external-location-managed-identity) | Create storage credential with Managed Identity | ✅ Best Practice |
| [external-location-keyvault](./external-location-keyvault) | Create storage credential with Service Principal (Key Vault) | ⚠️ When MI not possible |
| [external-location-service-principal](./external-location-service-principal) | Create storage credential with Service Principal | ❌ Not recommended |

## Example Comparison: External Locations

### Managed Identity (Recommended)

```
┌─────────────────────┐      ┌──────────────────────┐      ┌─────────────────┐
│  Databricks Unity   │──────│  Access Connector    │──────│  ADLS Gen2      │
│  Catalog            │      │  (Managed Identity)  │      │  Storage        │
└─────────────────────┘      └──────────────────────┘      └─────────────────┘
                                    │
                                    ▼
                             No secrets to manage!
```

### Service Principal with Key Vault

```
┌─────────────────────┐      ┌──────────────────────┐      ┌─────────────────┐
│  Databricks Unity   │──────│  Service Principal   │──────│  ADLS Gen2      │
│  Catalog            │      │                      │      │  Storage        │
└─────────────────────┘      └──────────────────────┘      └─────────────────┘
                                    │
                                    ▼
                            ┌──────────────────┐
                            │  Azure Key Vault │
                            │  (Secret Store)  │
                            └──────────────────┘
```

## Prerequisites

### Required Tools

- **Terraform** >= 1.0.0
- **Azure CLI** (for authentication)
- **Databricks CLI** (optional)

### Authentication

Configure Azure and Databricks authentication:

```powershell
# Azure authentication
az login
az account set --subscription "<subscription-id>"

# Set Databricks environment variables
$env:DATABRICKS_HOST = "https://<workspace>.azuredatabricks.net"
$env:DATABRICKS_TOKEN = "<personal-access-token>"

# Or use Azure CLI authentication for Databricks
$env:ARM_USE_CLI = "true"
```

### Required Azure Resources

| Example | Required Resources |
|---------|-------------------|
| basic-catalog-schema-table | Unity Catalog enabled workspace |
| external-location-managed-identity | Access Connector, ADLS Gen2 storage |
| external-location-keyvault | Key Vault, Service Principal, ADLS Gen2 |
| external-location-service-principal | Service Principal, ADLS Gen2 |

## Common Operations

### Initialize Example

```powershell
cd <example-directory>
terraform init
```

### Preview Changes

```powershell
terraform plan
```

### Apply Configuration

```powershell
terraform apply
```

### Destroy Resources

```powershell
terraform destroy
```

## Troubleshooting

### Authentication Errors

```
Error: cannot configure azure-cli authentication
```

**Solution:** Run `az login` and ensure you're logged into the correct subscription.

### Provider Errors

```
Error: Failed to query available provider packages
```

**Solution:** Check internet connectivity and run `terraform init -upgrade`.

### Permission Errors

```
Error: User does not have CREATE CATALOG permission
```

**Solution:** Ensure your user has Unity Catalog admin or appropriate metastore permissions.

## Contributing

When adding new examples:

1. Create a new directory under `examples/`
2. Add a `main.tf` with the example configuration
3. Add a `README.md` documenting usage
4. Update the `$Examples` hashtable in `run-examples.ps1`
5. Update this README with the new example

## Related Documentation

- [Architecture Overview](../docs/architecture.md)
- [Security Model](../docs/security-model.md)
- [Key Vault Integration](../docs/key-vault-integration.md)
- [UC Grants Module](../modules/uc-grants/README.md)
