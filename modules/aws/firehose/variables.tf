variable "env" {}
variable "slack_metrics_audit_log" {
  type = object({
    destination_bucket_arn        = string
    role_arn                      = string
    record_transformer_lambda_arn = string
  })
}
