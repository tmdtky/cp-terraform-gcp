variable "env" {}
variable "project" {}
variable "service_account_emails" {
  type = object({
    slack_metrics_backend = string
  })
}

variable "slack_metrics" {
  type = object({
    image_tag = string
  })
}
