resource "databricks_storage_credential" "sp" {
  name = "uc-sp-credential"

  azure_service_principal {
    directory_id   = var.tenant_id
    application_id = var.client_id
    client_secret  = var.client_secret
  }
}

resource "databricks_external_location" "raw" {
  name            = "raw"
  credential_name = databricks_storage_credential.sp.id
  url             = "abfss://raw@storageaccount.dfs.core.windows.net/"
}
