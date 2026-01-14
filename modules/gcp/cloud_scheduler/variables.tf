variable "env" {}
variable "project" {}
variable "slack_metrics" {
  type = object({
    service_account_email = string
  })
}
