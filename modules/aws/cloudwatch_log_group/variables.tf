variable "env" {}
variable "lambda_slack_metrics_api" {
  type = object({
    subscription_filter_iam_role_arn    = string
    subscription_filter_destination_arn = string
  })
}
