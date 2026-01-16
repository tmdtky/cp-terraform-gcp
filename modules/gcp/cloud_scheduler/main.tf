/************************************************************
Slack Metrics
************************************************************/
resource "google_cloud_scheduler_job" "slack_metrics_sync_workspaces" {
  project          = var.project
  name             = "slack-metrics-sync-workspaces-${var.env}"
  time_zone        = "Asia/Tokyo"
  attempt_deadline = "180s"
  paused           = !var.slack_metrics.enable
  region           = "asia-northeast1"
  schedule         = "0 1 * * *"
  http_target {
    http_method = "POST"
    uri         = local.cloud_run_job_url_slack_metrics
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
      scope                 = local.oauth_token_scope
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

resource "google_cloud_scheduler_job" "slack_metrics_sync_users" {
  project          = var.project
  name             = "slack-metrics-sync-users-${var.env}"
  time_zone        = "Asia/Tokyo"
  attempt_deadline = "180s"
  paused           = !var.slack_metrics.enable
  region           = "asia-northeast1"
  schedule         = "0 2 * * *"
  http_target {
    http_method = "POST"
    uri         = local.cloud_run_job_url_slack_metrics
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
                value = "sync-users"
              }
            ]
          }
        ]
      }
    }))
    oauth_token {
      scope                 = local.oauth_token_scope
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

/************************************************************
Cost Cutter
************************************************************/
resource "google_cloud_scheduler_job" "cost_cutter_stop_db_instance_cp" {
  project          = var.project
  name             = "cost-cutter-stop-db-instance-cp-${var.env}"
  time_zone        = "Asia/Tokyo"
  attempt_deadline = "180s"
  paused           = !var.cost_cutter.enable
  region           = "asia-northeast1"
  schedule         = "00 18 * * *"
  http_target {
    http_method = "PATCH"
    uri         = "https://sqladmin.googleapis.com/v1/projects/${var.project}/instances/cloud-pratica-${var.env}"
    headers = {
      Content-Type = "application/json"
    }
    body = base64encode(jsonencode({
      settings = {
        activationPolicy = "NEVER"
      }
    }))
    oauth_token {
      scope                 = local.oauth_token_scope
      service_account_email = var.cost_cutter.service_account_email
    }
  }
  retry_config {
    retry_count          = 3
    max_retry_duration   = "3600s" // 初回試行から最後のリトライまでの最大時間
    max_doublings        = 5       // 指数バックオフ
    min_backoff_duration = "10s"   // 初回試行からリトライまでの待ち時間
    max_backoff_duration = "60s"   // リトライ待ち時間の上限
  }
}

resource "google_cloud_scheduler_job" "cost_cutter_stop_gce_instance_bastion" {
  project          = var.project
  name             = "cost-cutter-stop-gce-instance-bastion-${var.env}"
  time_zone        = "Asia/Tokyo"
  attempt_deadline = "180s"
  paused           = !var.cost_cutter.enable
  region           = "asia-northeast1"
  schedule         = "00 18 * * *"
  http_target {
    http_method = "POST"
    uri         = "https://compute.googleapis.com/compute/v1/projects/${var.project}/zones/asia-northeast1-a/instances/bastion-${var.env}/stop"
    oauth_token {
      scope                 = local.oauth_token_scope
      service_account_email = var.cost_cutter.service_account_email
    }
  }
  retry_config {
    retry_count          = 3
    max_retry_duration   = "3600s" // 初回試行から最後のリトライまでの最大時間
    max_doublings        = 5       // 指数バックオフ
    min_backoff_duration = "10s"   // 初回試行からリトライまでの待ち時間
    max_backoff_duration = "60s"   // リトライ待ち時間の上限
  }
}
