variable "env" {}
variable "project" {}
variable "slack_metrics_api" {
  type = object({
    image_uri = string
  })
}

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
      container_concurrency = 50
      service_account_name  = "slack-metrics-stg@cp-main-stg.iam.gserviceaccount.com"
      timeout_seconds       = 30
      containers {
        args    = []
        command = []
        image   = "asia-northeast1-docker.pkg.dev/cp-main-stg/cloud-pratica-stg/slack-metrics@sha256:0026d14eba4acf1c700748e73152d763a82afece81151a267817d75974fbd7d4"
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
          name  = "POSTGRES_MAIN_DB_NAME"
          value = "postgres"
        }
        env {
          name = "POSTGRES_MAIN_HOST"
          value_from {
            secret_key_ref {
              key  = "latest"
              name = "db-main-host-${var.env}"
            }
          }
        }
        env {
          name = "POSTGRES_MAIN_PASSWORD"
          value_from {
            secret_key_ref {
              key  = "latest"
              name = "db-main-postgres-password-${var.env}"
            }
          }
        }
        env {
          name  = "POSTGRES_MAIN_SSL_MODE"
          value = "require"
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
}
