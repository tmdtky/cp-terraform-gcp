# valueはコンソールから入れるので、ここでは箱だけ登録する
resource "aws_secretsmanager_secret" "db_main_host" {
  name        = "cp-db-main-host-${var.env}"
  description = "RDS cloud-pratica instance main host"
}

resource "aws_secretsmanager_secret" "db_user_main_operator" {
  name        = "cp-db-user-main-operator-${var.env}"
  description = "DB user for main operator"
}

resource "aws_secretsmanager_secret" "db_user_slack_metrics" {
  name        = "cp-db-user-slack-metrics-${var.env}"
  description = "DB user for slack metrics"
}
