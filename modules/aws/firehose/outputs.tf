output "arn_slack_metrics_audit_log" {
  value = aws_kinesis_firehose_delivery_stream.slack_metrics_audit_log.arn
}
