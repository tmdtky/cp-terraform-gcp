output "arn_db_main_host" {
  value = aws_secretsmanager_secret.db_main_host.arn
}

output "arn_db_user_main_operator" {
  value = aws_secretsmanager_secret.db_user_main_operator.arn
}

output "arn_db_user_slack_metrics" {
  value = aws_secretsmanager_secret.db_user_slack_metrics.arn
}
