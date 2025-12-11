resource "google_certificate_manager_certificate_map" "main" {
  project = var.project
  name    = var.name
}

resource "google_certificate_manager_certificate_map_entry" "main" {
  for_each     = { for entry in var.entries : entry.name => entry }
  project      = var.project
  name         = each.value.name
  hostname     = each.value.hostname
  certificates = [each.value.certificate_id]
  map          = google_certificate_manager_certificate_map.main.name
}
