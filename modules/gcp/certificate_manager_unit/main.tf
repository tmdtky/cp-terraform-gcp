resource "google_certificate_manager_certificate" "main" {
  project  = var.project
  name     = var.name
  location = var.location
  managed {
    domains = [var.domain]
  }
  // MEMO: dns_authorizations は自動生成されるため
  lifecycle {
    ignore_changes = [
      managed[0].dns_authorizations,
    ]
  }
}
