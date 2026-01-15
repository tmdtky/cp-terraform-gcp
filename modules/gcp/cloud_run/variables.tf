variable "env" {}
variable "project" {}
variable "service_account_emails" {
  type = object({
    slack_metrics_backend = string
    db_migrator           = string
    cloud_tasks           = string
  })
}

variable "slack_metrics" {
  type = object({
    image_tag = string
  })
}

variable "db_migrator" {
  type = object({
    image_tag = string
  })
}

locals {
  vpc                   = "cloud-pratica-${var.env}"
  subnet                = "tokyo-1-${var.env}"
  artifact_registry_url = "asia-northeast1-docker.pkg.dev/${var.project}/cloud-pratica-${var.env}"

  # slack_metrics の環境変数定義
  slack_metrics_env = {
    # 通常の環境変数
    plain = [
      {
        name  = "PROJECT_ID"
        value = var.project
      },
      {
        name  = "API_ENABLE_LOG_EXCLUSION"
        value = "true"
      },
      {
        name  = "GOCONF"
        value = "/app/config/config.toml.tmpl"
      },
      {
        name  = "POSTGRES_MAIN_SSL_MODE"
        value = "require"
      },
      {
        name  = "SLACK_USE_MOCK"
        value = "false"
      },
    ]
    # Secret Manager から取得する環境変数
    secrets = [
      {
        name        = "POSTGRES_MAIN_HOST"
        secret_name = "db-cloud-pratica-host-${var.env}"
      },
      {
        name        = "POSTGRES_MAIN_USER"
        secret_name = "db-slack-metrics-user-${var.env}"
      },
      {
        name        = "POSTGRES_MAIN_PASSWORD"
        secret_name = "db-slack-metrics-password-${var.env}"
      }
    ]
  }
}
