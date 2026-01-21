# Basic Catalog Schema Table Example

This example demonstrates how to use the `uc-grants` module to configure Unity Catalog grants on catalogs, schemas, and tables.

## Overview

This configuration sets up:
- **Catalog grants** for the `main` catalog
- **BROWSE** permission for all account users
- **USE_CATALOG** and **CREATE_SCHEMA** permissions for the `data-engineers` group

## Prerequisites

1. Azure Databricks workspace with Unity Catalog enabled
2. Terraform >= 1.0.0
3. Databricks provider configured with authentication
4. Existing catalog named `main`
5. Existing principal group `data-engineers`

## Usage

### 1. Initialize Terraform

```bash
terraform init
```

### 2. Review the execution plan

```bash
terraform plan
```

### 3. Apply the configuration

```bash
terraform apply
```

## Variables

This example uses default values. To customize, create a `terraform.tfvars` file:

```hcl
# No additional variables required for this basic example
```

## Outputs

After applying, you can verify grants using:

```sql
-- In Databricks SQL
SHOW GRANTS ON CATALOG main;
```

## Clean Up

```bash
terraform destroy
```

## Notes

- The `uc-grants` module provides a flexible way to manage Unity Catalog permissions
- Grants can be configured for catalogs, schemas, tables, volumes, and other securable objects
- Always follow the principle of least privilege when assigning permissions
