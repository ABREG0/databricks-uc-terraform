# External location using Managed Identity (recommended)

resource "databricks_storage_credential" "mi" {
  name = "uc-mi-credential"

  azure_managed_identity {
    access_connector_id = azurerm_databricks_access_connector.this.id
  }
}

resource "databricks_external_location" "raw" {
  name            = "raw"
  credential_name = databricks_storage_credential.mi.id
  url             = "abfss://raw@storageaccount.dfs.core.windows.net/"
}
