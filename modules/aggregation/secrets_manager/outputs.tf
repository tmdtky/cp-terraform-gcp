output "arn_db_host_main_instance" {
  value = aws_secretsmanager_secret.db_host_main_instance.arn
}

output "arn_db_user_operator" {
  value = aws_secretsmanager_secret.db_user_operator.arn
}

output "arn_db_user_slack_metrics" {
  value = aws_secretsmanager_secret.db_user_slack_metrics.arn
}
