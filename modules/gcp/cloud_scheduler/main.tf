resource "google_cloud_scheduler_job" "slack_metrics_sync_workspaces" {
  project          = var.project
  name             = "slack-metrics-sync-workspaces-${var.env}"
  time_zone        = "Asia/Tokyo"
  attempt_deadline = "180s"
  paused           = true
  region           = "asia-northeast1"
  schedule         = "0 1 * * *"
  http_target {
    http_method = "POST"
    uri         = "https://asia-northeast1-run.googleapis.com/apis/run.googleapis.com/v1/namespaces/cp-main-stg/jobs/slack-metrics-batch-stg:run"
    headers = {
      Content-Type = "application/json"
    }
    body = base64encode(jsonencode({
      overrides = {
        containerOverrides = [
          {
            env = [
              {
                name  = "TYPE"
                value = "sync-workspaces"
              }
            ]
          }
        ]
      }
    }))
    oauth_token {
      scope                 = "https://www.googleapis.com/auth/cloud-platform"
      service_account_email = var.slack_metrics.service_account_email
    }
  }
  retry_config {
    max_backoff_duration = "60s"
    max_doublings        = 5
    max_retry_duration   = "600s"
    min_backoff_duration = "10s"
    retry_count          = 1
  }
}
