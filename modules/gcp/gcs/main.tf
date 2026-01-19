resource "google_storage_bucket" "slack_metrics" {
  project                     = var.project
  name                        = "slack-metrics-${var.env}"
  location                    = "ASIA-NORTHEAST1"
  public_access_prevention    = "inherited"
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  hierarchical_namespace {
    enabled = false
  }
  soft_delete_policy {
    retention_duration_seconds = 604800 // 7 days
  }
}

resource "google_storage_bucket_iam_member" "slack_metrics_all_users" {
  for_each = toset([
    "roles/storage.objectViewer",
  ])
  bucket = google_storage_bucket.slack_metrics.name
  member = "allUsers"
  role   = each.value
}
