resource "google_dns_managed_zone" "main" {
  project    = var.project
  name       = var.name
  dns_name   = "${var.dns_name}."
  visibility = "public"
  cloud_logging_config {
    enable_logging = false
  }
}

resource "google_dns_record_set" "main" {
  for_each     = { for r in var.record_sets : "${r.name}-${r.type}" => r }
  project      = var.project
  managed_zone = google_dns_managed_zone.main.name
  name         = "${each.value.name}.${var.dns_name}."
  rrdatas      = each.value.values
  ttl          = each.value.ttl
  type         = each.value.type
}
