data "aws_batch_job_definition" "slack_metrics" {
  name = "slack-metrics-${var.env}"
}

output "job_queue_arn_slack_metrics" {
  value = aws_batch_job_queue.slack_metrics.arn
}

output "job_definition_arn_slack_metrics" {
  value = data.aws_batch_job_definition.slack_metrics.arn_prefix
}
