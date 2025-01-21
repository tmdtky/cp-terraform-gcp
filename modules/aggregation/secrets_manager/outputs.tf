output "arn_db_host_main" {
  value = aws_secretsmanager_secret.db_host_main.arn
}
output "arn_db_password_slack_metrics" {
  value = aws_secretsmanager_secret.db_password_slack_metrics.arn
}
output "arn_db_username_slack_metrics" {
  value = aws_secretsmanager_secret.db_username_slack_metrics.arn
}
