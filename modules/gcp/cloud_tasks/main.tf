resource "google_cloud_tasks_queue" "slack_metrics_sync_workspace" {
  project       = var.project
  name          = "slack-metrics-sync-workspace-${var.env}"
  location      = "asia-northeast1"
  desired_state = "RUNNING"
  rate_limits {
    max_concurrent_dispatches = 100
    max_dispatches_per_second = 10
  }
  retry_config {
    max_attempts       = 3
    max_backoff        = "80s"
    max_doublings      = 3
    max_retry_duration = "1200s"
    min_backoff        = "10s"
  }
}
