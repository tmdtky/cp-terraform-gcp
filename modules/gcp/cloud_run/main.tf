resource "google_cloud_run_service" "slack_metrics_api" {
  project                    = var.project
  name                       = "slack-metrics-api-${var.env}"
  location                   = "asia-northeast1"
  autogenerate_revision_name = false
  template {
    metadata {
      annotations = {
        "autoscaling.knative.dev/maxScale"      = "20"
        "run.googleapis.com/client-name"        = "cloud-console"
        "run.googleapis.com/cloudsql-instances" = "${var.project}:asia-northeast1:cloud-pratica-${var.env}"
        "run.googleapis.com/network-interfaces" = "[{\"network\":\"cloud-pratica-stg\",\"subnetwork\":\"tokyo-1-stg\"}]"
        "run.googleapis.com/startup-cpu-boost"  = "true"
        "run.googleapis.com/vpc-access-egress"  = "private-ranges-only"
      }
    }
    spec {
      service_account_name  = var.service_account_emails.slack_metrics_backend
      container_concurrency = 50
      timeout_seconds       = 30
      containers {
        args    = []
        command = []
        image   = "asia-northeast1-docker.pkg.dev/${var.project}/cloud-pratica-${var.env}/slack-metrics:${var.slack_metrics.image_tag}"
        name    = "api"
        env {
          name  = "API_ENABLE_LOG_EXCLUSION"
          value = "true"
        }
        env {
          name  = "GOCONF"
          value = "/app/config/config.toml.tmpl"
        }
        env {
          name  = "POSTGRES_MAIN_SSL_MODE"
          value = "require"
        }
        env {
          name = "POSTGRES_MAIN_HOST"
          value_from {
            secret_key_ref {
              key  = "latest"
              name = "db-cloud-pratica-host-${var.env}"
            }
          }
        }
        env {
          name = "POSTGRES_MAIN_USER"
          value_from {
            secret_key_ref {
              key  = "latest"
              name = "db-slack-metrics-user-${var.env}"
            }
          }
        }
        env {
          name = "POSTGRES_MAIN_PASSWORD"
          value_from {
            secret_key_ref {
              key  = "latest"
              name = "db-slack-metrics-password-${var.env}"
            }
          }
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
          protocol       = null
        }
        resources {
          limits = {
            cpu    = "1000m"
            memory = "256Mi"
          }
          requests = {}
        }
      }
    }
  }
  # lifecycle {
  #   ignore_changes = [
  #     template[0].spec[0].containers[0].image,
  #   ]
  # }
}
