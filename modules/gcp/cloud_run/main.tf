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
        "run.googleapis.com/cloudsql-instances" = local.cloud_sql_instance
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
        volume_mounts {
          mount_path = "/cloudsql"
          name       = "cloudsql"
        }
      }
      volumes {
        name = "cloudsql"
        cloud_sql_instance {
          instances = [local.cloud_sql_instance]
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
    ]
  }
}
