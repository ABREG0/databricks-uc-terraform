variable "grants" {
  description = "Map of Unity Catalog grants"
  type = map(object({
    securable_type = string
    securable_id   = string
    grants = list(object({
      principal  = string
      privileges = list(string)
    }))
  }))
}
