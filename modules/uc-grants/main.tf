locals {
  grants = var.grants
}

resource "databricks_grants" "this" {
  for_each = local.grants

  

  dynamic "grant" {
    for_each = each.value.grants
    content {
      principal  = grant.value.principal
      privileges = grant.value.privileges
    }
  }
}
