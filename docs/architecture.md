# Unity Catalog Architecture

## Permission Hierarchy

Metastore (no inheritance)
  └─ Catalog
       └─ Schema
            └─ Table / View / Volume

Terraform uses **databricks_grants** which is:
- Authoritative per securable
- Overwrites manual UI changes
- Recommended for governance-controlled environments

All permissions are defined once and centrally.
