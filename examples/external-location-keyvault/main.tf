data "azurerm_key_vault_secret" "sp_secret" {
  name         = "databricks-sp-secret"
  key_vault_id = var.key_vault_id
}

resource "databricks_storage_credential" "sp" {
  name = "uc-sp-kv-credential"

  azure_service_principal {
    directory_id   = var.tenant_id
    application_id = var.client_id
    client_secret  = data.azurerm_key_vault_secret.sp_secret.value
  }
}
