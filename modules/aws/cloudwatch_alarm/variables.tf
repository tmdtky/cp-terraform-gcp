variable "env" {}
variable "sns_topic_arn_ntf_alarm" {}

locals {
  server_error_slack_metrics_api = {
    threshold = 10 // 回
  }
  rds_cpu_cloud_pratica = {
    threshold = 70 // %
  }
}
