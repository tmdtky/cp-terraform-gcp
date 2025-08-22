resource "aws_cloudwatch_log_group" "lambda_slack_metrics_api" {
  name              = "/aws/lambda/slack-metrics-api-${var.env}"
  log_group_class   = "STANDARD"
  retention_in_days = 0
  skip_destroy      = false
}

resource "aws_cloudwatch_log_subscription_filter" "lambda_slack_metrics_api_audit_log" {
  name            = "audit-log"
  log_group_name  = aws_cloudwatch_log_group.lambda_slack_metrics_api.name
  filter_pattern  = "audit_log"
  role_arn        = var.lambda_slack_metrics_api.subscription_filter_iam_role_arn
  destination_arn = var.lambda_slack_metrics_api.subscription_filter_destination_arn
}

resource "aws_cloudwatch_log_metric_filter" "lambda_slack_metrics_api_500_error" {
  log_group_name = aws_cloudwatch_log_group.lambda_slack_metrics_api.name
  name           = "500Error"
  pattern        = "%ERROR|panic recovered%"
  region         = "ap-northeast-1"
  metric_transformation {
    name          = "500ErrorCount"
    namespace     = "${var.env}/slack-metrics/api"
    unit          = "None"
    value         = "1"
    default_value = null
    dimensions    = {}
  }
}
