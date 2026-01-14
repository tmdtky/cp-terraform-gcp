variable "env" {}
variable "project" {}
variable "slack_metrics" {
  type = object({
    service_account_email = string
    enable                = optional(bool, false)
  })
}

variable "cost_cutter" {
  type = object({
    service_account_email = string
    enable                = optional(bool, false)
  })
}

locals {
  oauth_token_scope               = "https://www.googleapis.com/auth/cloud-platform"
  cloud_run_job_url_slack_metrics = "https://asia-northeast1-run.googleapis.com/apis/run.googleapis.com/v1/namespaces/${var.project}/jobs/slack-metrics-batch-${var.env}:run"
}
