variable "env" {}
variable "project" {}
variable "service_account_emails" {
  type = object({
    slack_metrics_backend = string
    db_migrator           = string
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
  cloud_sql_instance    = "${var.project}:asia-northeast1:cloud-pratica-${var.env}"
}
