resource "google_cloud_run_service" "slack_metrics_api" {
  project                    = var.project
  name                       = "slack-metrics-api-${var.env}"
  location                   = "asia-northeast1"
  autogenerate_revision_name = false
  template {
    metadata {
      annotations = {
        "autoscaling.knative.dev/maxScale" = "20"
        "run.googleapis.com/client-name"   = "cloud-console"
        "run.googleapis.com/network-interfaces" = jsonencode([
          {
            network    = local.vpc
            subnetwork = local.subnet
          }
        ])
        "run.googleapis.com/startup-cpu-boost" = "true"
        "run.googleapis.com/vpc-access-egress" = "private-ranges-only"
      }
    }
    spec {
      service_account_name  = var.service_account_emails.slack_metrics_backend
      container_concurrency = 50
      timeout_seconds       = 30
      containers {
        name  = "api"
        image = "${local.artifact_registry_url}/slack-metrics:${var.slack_metrics.image_tag}"
        # 通常の環境変数
        dynamic "env" {
          for_each = local.slack_metrics_env.plain
          content {
            name  = env.value.name
            value = env.value.value
          }
        }
        # Secret Manager から取得する環境変数
        dynamic "env" {
          for_each = local.slack_metrics_env.secrets
          content {
            name = env.value.name
            value_from {
              secret_key_ref {
                key  = "latest"
                name = env.value.secret_name
              }
            }
          }
        }
        env {
          name  = "CLOUDTASKS_SYNC_WORKSPACE_USE_MOCK"
          value = "false"
        }
        env {
          name  = "CLOUDTASKS_SYNC_WORKSPACE_QUEUE_NAME"
          value = "slack-metrics-sync-workspace-${var.env}"
        }
        env {
          name  = "CLOUDTASKS_SYNC_WORKSPACE_TARGET_BASE_URL"
          value = google_cloud_run_service.slack_metrics_worker.status[0].url
        }
        env {
          name  = "CLOUDTASKS_SYNC_WORKSPACE_SERVICE_ACCOUNT_EMAIL"
          value = var.service_account_emails.cloud_tasks
        }
        liveness_probe {
          failure_threshold     = 3
          initial_delay_seconds = 0
          period_seconds        = 10
          timeout_seconds       = 1
          http_get {
            path = "/api/health"
            port = 8080
          }
        }
        ports {
          container_port = 8080
          name           = "http1"
        }
        resources {
          limits = {
            cpu    = "1000m"
            memory = "256Mi"
          }
        }
      }
    }
  }
  lifecycle {
    ignore_changes = [
      template[0].spec[0].containers[0].image,
      template[0].metadata[0].annotations["run.googleapis.com/client-name"],
      template[0].metadata[0].annotations["run.googleapis.com/client-version"],
    ]
  }
}

resource "google_cloud_run_service" "slack_metrics_worker" {
  project                    = var.project
  name                       = "slack-metrics-worker-${var.env}"
  location                   = "asia-northeast1"
  autogenerate_revision_name = false
  template {
    metadata {
      annotations = {
        "autoscaling.knative.dev/maxScale" = "20"
        "run.googleapis.com/client-name"   = "cloud-console"
        "run.googleapis.com/network-interfaces" = jsonencode([
          {
            network    = local.vpc
            subnetwork = local.subnet
          }
        ])
        "run.googleapis.com/startup-cpu-boost" = "true"
        "run.googleapis.com/vpc-access-egress" = "private-ranges-only"
      }
    }
    spec {
      service_account_name  = var.service_account_emails.slack_metrics_backend
      container_concurrency = 10
      timeout_seconds       = 1800
      containers {
        name  = "worker"
        image = "${local.artifact_registry_url}/slack-metrics:${var.slack_metrics.image_tag}"
        # 通常の環境変数
        dynamic "env" {
          for_each = local.slack_metrics_env.plain
          content {
            name  = env.value.name
            value = env.value.value
          }
        }
        # Worker モード用の環境変数
        env {
          name  = "MODE"
          value = "worker"
        }
        # Secret Manager から取得する環境変数
        dynamic "env" {
          for_each = local.slack_metrics_env.secrets
          content {
            name = env.value.name
            value_from {
              secret_key_ref {
                key  = "latest"
                name = env.value.secret_name
              }
            }
          }
        }
        liveness_probe {
          failure_threshold     = 3
          initial_delay_seconds = 0
          period_seconds        = 10
          timeout_seconds       = 1
          http_get {
            path = "/worker/health"
            port = 8080
          }
        }
        ports {
          container_port = 8080
          name           = "http1"
        }
        resources {
          limits = {
            cpu    = "1000m"
            memory = "256Mi"
          }
        }
      }
    }
  }
  lifecycle {
    ignore_changes = [
      template[0].spec[0].containers[0].image,
      template[0].metadata[0].annotations["run.googleapis.com/client-name"],
      template[0].metadata[0].annotations["run.googleapis.com/client-version"],
    ]
  }
}

resource "google_cloud_run_v2_job" "slack_metrics_batch" {
  project  = var.project
  name     = "slack-metrics-batch-${var.env}"
  location = "asia-northeast1"
  client   = "cloud-console"
  template {
    parallelism = 1
    task_count  = 1
    template {
      max_retries     = 3
      service_account = var.service_account_emails.slack_metrics_backend
      timeout         = "600s"
      containers {
        name  = "batch"
        image = "${local.artifact_registry_url}/slack-metrics:${var.slack_metrics.image_tag}"
        # 通常の環境変数
        dynamic "env" {
          for_each = local.slack_metrics_env.plain
          content {
            name  = env.value.name
            value = env.value.value
          }
        }
        # バッチ実行モード用の環境変数
        env {
          name  = "MODE"
          value = "batch"
        }
        # バッチの種類をデフォルトで指定する

        env {
          name  = "TYPE"
          value = "sync-workspaces"
        }
        # Secret Manager から取得する環境変数
        dynamic "env" {
          for_each = local.slack_metrics_env.secrets
          content {
            name = env.value.name
            value_source {
              secret_key_ref {
                secret  = env.value.secret_name
                version = "latest"
              }
            }
          }
        }
        resources {
          limits = {
            cpu    = "1000m"
            memory = "512Mi"
          }
        }
      }
      vpc_access {
        egress = "PRIVATE_RANGES_ONLY"
        network_interfaces {
          network    = local.vpc
          subnetwork = local.subnet
        }
      }
    }
  }
  lifecycle {
    ignore_changes = [
      template[0].template[0].containers[0].image,
      client,
      client_version,
    ]
  }
}

resource "google_cloud_run_v2_job" "db_migrator" {
  project  = var.project
  name     = "db-migrator-${var.env}"
  client   = "cloud-console"
  location = "asia-northeast1"
  template {
    parallelism = 1
    task_count  = 1
    template {
      max_retries     = 3
      service_account = var.service_account_emails.db_migrator
      timeout         = "600s"
      containers {
        name  = "app"
        image = "${local.artifact_registry_url}/db-migrator:${var.db_migrator.image_tag}"
        env {
          name  = "SSL_MODE"
          value = "require"
        }
        env {
          name = "DB_PASSWORD"
          value_source {
            secret_key_ref {
              secret  = "db-db-migrator-password-${var.env}"
              version = "latest"
            }
          }
        }
        env {
          name = "DB_HOST"
          value_source {
            secret_key_ref {
              secret  = "db-cloud-pratica-host-${var.env}"
              version = "latest"
            }
          }
        }
        env {
          name = "DB_USER"
          value_source {
            secret_key_ref {
              secret  = "db-db-migrator-user-${var.env}"
              version = "latest"
            }
          }
        }
        resources {
          limits = {
            cpu    = "1000m"
            memory = "512Mi"
          }
        }
      }
      vpc_access {
        egress = "PRIVATE_RANGES_ONLY"
        network_interfaces {
          network    = local.vpc
          subnetwork = local.subnet
        }
      }
    }
  }
  lifecycle {
    ignore_changes = [
      template[0].template[0].containers[0].image,
      client,
      client_version,
    ]
  }
}
