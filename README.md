# Databricks Unity Catalog – Terraform Reference Implementation

This repository provides an enterprise-ready Terraform design for managing
**Azure Databricks Unity Catalog permissions** as code.

## Key Features
- Authoritative UC permissions using databricks_grants
- Reusable Terraform module
- Support for:
  - Metastore, Catalog, Schema, Table permissions
  - External Locations
  - Storage Credentials
- Azure Managed Identity and Service Principal models
- Azure Key Vault integration for secrets

## Repo Structure
See /docs for architecture and security rationale.
See /examples for runnable scenarios.
