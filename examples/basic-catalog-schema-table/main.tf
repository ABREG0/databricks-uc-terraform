module "uc_grants" {
  source = "../../modules/uc-grants"

  grants = {
    catalog_main = {
      securable_type = "catalog"
      securable_id   = "main"
      grants = [
        {
          principal  = "account users"
          privileges = ["BROWSE"]
        },
        {
          principal  = "data-engineers"
          privileges = ["USE_CATALOG", "CREATE_SCHEMA"]
        }
      ]
    }
  }
}
