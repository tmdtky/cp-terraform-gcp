# valueはコンソールから入れるので、ここでは箱だけ登録する
resource "aws_secretsmanager_secret" "db_host_main" {
  name        = "cp-db-host-main-${var.env}"
  description = "RDS cloud-pratica instance host main"
}
resource "aws_secretsmanager_secret" "db_password_slack_metrics" {
  name        = "cp-db-password-slack-metrics-${var.env}"
  description = "DB password slack metrics"
}
resource "aws_secretsmanager_secret" "db_username_slack_metrics" {
  name        = "cp-db-username-slack-metrics-${var.env}"
  description = "DB username slack metrics"
}
