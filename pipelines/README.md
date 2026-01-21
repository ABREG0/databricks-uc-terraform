# Azure DevOps Pipeline Documentation

This document provides comprehensive instructions for setting up and using the Azure DevOps pipeline to deploy Databricks Unity Catalog Terraform configurations.

## Table of Contents

1. [Overview](#overview)
2. [Prerequisites](#prerequisites)
3. [Setup Instructions](#setup-instructions)
4. [Pipeline Configuration](#pipeline-configuration)
5. [Running the Pipeline](#running-the-pipeline)
6. [Troubleshooting](#troubleshooting)

---

## Overview

The pipeline automates the deployment of Databricks Unity Catalog configurations through the following stages:

```
┌─────────────┐    ┌────────────────┐    ┌──────────┐    ┌─────────┐
│  Validate   │───▶│ Security Scan  │───▶│   Plan   │───▶│  Apply  │
│  (fmt,init) │    │    (tfsec)     │    │          │    │(approval)│
└─────────────┘    └────────────────┘    └──────────┘    └─────────┘
```

### Pipeline Features

- ✅ **Multi-stage deployment** with validation, security scanning, planning, and applying
- ✅ **Manual approval gates** for production deployments
- ✅ **Security scanning** with tfsec
- ✅ **Parameterized runs** for different environments and examples
- ✅ **Artifact publishing** for plan review
- ✅ **Remote state management** with Azure Storage

---

## Prerequisites

### 1. Azure Resources

Create the following Azure resources before setting up the pipeline:

#### Terraform State Storage Account

```bash
# Create resource group for Terraform state
az group create \
  --name rg-terraform-state \
  --location eastus2

# Create storage account
az storage account create \
  --name stterraformstate \
  --resource-group rg-terraform-state \
  --sku Standard_LRS \
  --encryption-services blob \
  --min-tls-version TLS1_2

# Create container for state files
az storage container create \
  --name tfstate \
  --account-name stterraformstate
```

#### Service Principal for Pipeline

```bash
# Create service principal
az ad sp create-for-rbac \
  --name "sp-terraform-pipeline" \
  --role Contributor \
  --scopes /subscriptions/<subscription-id>

# Note: Save the output - you'll need appId, password, and tenant
```

### 2. Azure DevOps Requirements

- Azure DevOps organization and project
- Terraform extension installed from [Visual Studio Marketplace](https://marketplace.visualstudio.com/items?itemName=ms-devlabs.custom-terraform-tasks)
- Agent pool with Ubuntu agents (or use Microsoft-hosted agents)

### 3. Databricks Requirements

- Databricks workspace with Unity Catalog enabled
- Personal Access Token (PAT) or Service Principal for Databricks authentication
- Unity Catalog metastore assigned to workspace

---

## Setup Instructions

### Step 1: Install Azure DevOps Extensions

1. Navigate to your Azure DevOps organization
2. Go to **Organization Settings** → **Extensions** → **Browse Marketplace**
3. Search and install:
   - **Terraform** by Microsoft DevLabs
   - **Replace Tokens** (optional, for variable substitution)

### Step 2: Create Service Connections

#### Azure Resource Manager Connection

1. Go to **Project Settings** → **Service connections**
2. Click **New service connection** → **Azure Resource Manager**
3. Select **Service principal (automatic)** or **Service principal (manual)**
4. Configure:
   - **Connection name**: `azure-dev-connection` (or your preferred name)
   - **Subscription**: Select your Azure subscription
   - **Resource group**: Leave empty for subscription-level access
5. Click **Save**

#### Grant Permissions

```bash
# Grant the service principal access to Databricks workspace
az role assignment create \
  --assignee <service-principal-app-id> \
  --role "Contributor" \
  --scope /subscriptions/<sub-id>/resourceGroups/<rg>/providers/Microsoft.Databricks/workspaces/<workspace>

# Grant access to Key Vault (if using external-location-keyvault example)
az keyvault set-policy \
  --name <key-vault-name> \
  --spn <service-principal-app-id> \
  --secret-permissions get list
```

### Step 3: Create Variable Groups

1. Go to **Pipelines** → **Library** → **+ Variable group**
2. Create variable groups for each environment:

#### Variable Group: `databricks-uc-dev`

| Variable Name | Value | Secret |
|--------------|-------|--------|
| `azureServiceConnection` | azure-dev-connection | No |
| `tfStateResourceGroup` | rg-terraform-state | No |
| `tfStateStorageAccount` | stterraformstatedev | No |
| `databricksHost` | https://adb-xxx.azuredatabricks.net | No |
| `databricksToken` | dapi... | **Yes** |
| `tenantId` | xxxxxxxx-xxxx-xxxx-xxxx | No |
| `clientId` | xxxxxxxx-xxxx-xxxx-xxxx | No |
| `clientSecret` | ******* | **Yes** |
| `keyVaultId` | /subscriptions/.../vaults/kv-name | No |

### Step 4: Create Environments with Approvals

1. Go to **Pipelines** → **Environments**
2. Create environments:
   - `dev` - No approvals (optional)
   - `staging` - Require 1 approval
   - `prod` - Require 2 approvals
   - `prod-destroy` - Require 2 approvals + timeout

#### Configure Approval Gates

1. Click on the environment (e.g., `prod`)
2. Click **⋮** → **Approvals and checks**
3. Add **Approvals**:
   - Add approvers (users or groups)
   - Set timeout (e.g., 72 hours)
   - Enable "Allow approvers to approve their own runs" (optional)

### Step 5: Create the Pipeline

1. Go to **Pipelines** → **New pipeline**
2. Select **GitHub** (or Azure Repos)
3. Select your repository: `ABREG0/databricks-uc-terraform`
4. Select **Existing Azure Pipelines YAML file**
5. Path: `/pipelines/azure-pipelines.yml`
6. Click **Continue** → **Save** (don't run yet)

### Step 6: Configure Pipeline Variables

1. Edit the pipeline
2. Click **Variables** → **Variable groups**
3. Link the appropriate variable group (e.g., `databricks-uc-dev`)

---

## Pipeline Configuration

### Pipeline Parameters

| Parameter | Description | Options |
|-----------|-------------|---------|
| `environment` | Target deployment environment | dev, staging, prod |
| `terraformAction` | Terraform operation to perform | plan, apply, destroy |
| `exampleToRun` | Which example configuration to deploy | See list below |

### Available Examples

| Example | Description |
|---------|-------------|
| `basic-catalog-schema-table` | Configure UC grants on catalogs/schemas |
| `external-location-managed-identity` | Storage credential with Managed Identity |
| `external-location-keyvault` | Storage credential with Key Vault |
| `external-location-service-principal` | Storage credential with SP (not recommended) |

### Pipeline Stages

```yaml
stages:
  - Validate      # terraform init, validate, fmt check
  - SecurityScan  # tfsec security analysis
  - Plan          # terraform plan with artifact
  - Apply         # terraform apply (requires approval)
  - Destroy       # terraform destroy (requires approval)
```

---

## Running the Pipeline

### Option 1: Manual Run (Recommended for first time)

1. Go to **Pipelines** → Select the pipeline
2. Click **Run pipeline**
3. Configure parameters:
   - **Environment**: `dev`
   - **Terraform Action**: `plan`
   - **Example to Run**: `basic-catalog-schema-table`
4. Click **Run**

### Option 2: Run via Azure CLI

```bash
# Install Azure DevOps extension
az extension add --name azure-devops

# Configure defaults
az devops configure --defaults organization=https://dev.azure.com/YOUR_ORG project=YOUR_PROJECT

# Run pipeline with parameters
az pipelines run \
  --name "databricks-uc-terraform" \
  --parameters environment=dev terraformAction=plan exampleToRun=basic-catalog-schema-table
```

### Option 3: Trigger via Git Push

Push to `main` or `master` branch to trigger automatically:

```bash
git add .
git commit -m "Update Terraform configuration"
git push origin main
```

---

## Deployment Workflow

### Development Workflow

```
1. Developer creates feature branch
2. Makes changes to Terraform code
3. Creates Pull Request to main
4. PR triggers pipeline (plan only)
5. Review plan output
6. Merge PR
7. Main branch triggers pipeline
8. Manual approval for apply
9. Changes deployed to dev environment
```

### Production Workflow

```
1. Changes validated in dev
2. Run pipeline with environment=prod
3. Review plan output
4. Get approval from 2 approvers
5. Apply executed
6. Verify deployment in Databricks
```

---

## Troubleshooting

### Common Issues

#### Error: "Backend configuration changed"

```bash
# Solution: Re-initialize with reconfigure
terraform init -reconfigure
```

#### Error: "No credentials found for Databricks"

Ensure environment variables are set correctly:
```yaml
env:
  DATABRICKS_HOST: $(databricksHost)
  DATABRICKS_TOKEN: $(databricksToken)
```

#### Error: "Permission denied on storage account"

```bash
# Grant Storage Blob Data Contributor role
az role assignment create \
  --assignee <service-principal-id> \
  --role "Storage Blob Data Contributor" \
  --scope /subscriptions/<sub>/resourceGroups/<rg>/providers/Microsoft.Storage/storageAccounts/<account>
```

#### Error: "terraform: command not found"

Ensure Terraform installer task is included:
```yaml
- task: TerraformInstaller@1
  inputs:
    terraformVersion: '1.6.0'
```

### Debugging Tips

1. **Enable System Diagnostics**:
   - Run pipeline with `System.Debug` = `true`

2. **View Terraform Plan**:
   - Download the `terraform-plan` artifact
   - Run `terraform show tfplan` locally

3. **Check Variable Values**:
   ```yaml
   - script: |
       echo "Workspace: $(workingDirectory)"
       echo "Environment: ${{ parameters.environment }}"
     displayName: 'Debug Variables'
   ```

---

## Security Best Practices

1. **Never commit secrets** to the repository
2. **Use Variable Groups** with secret variables
3. **Enable branch policies** on main branch
4. **Require PR reviews** before merge
5. **Use environments with approvals** for production
6. **Rotate credentials** regularly
7. **Enable audit logging** in Azure DevOps

---

## Related Documentation

- [Azure DevOps Pipelines](https://docs.microsoft.com/azure/devops/pipelines/)
- [Terraform AzureRM Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest)
- [Databricks Terraform Provider](https://registry.terraform.io/providers/databricks/databricks/latest)
- [Examples README](../examples/README.md)
- [Security Model](../docs/security-model.md)
