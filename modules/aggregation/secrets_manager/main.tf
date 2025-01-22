# valueはコンソールから入れるので、ここでは箱だけ登録する
resource "aws_secretsmanager_secret" "db_host_main_instance" {
  name        = "cp-db-host-main-instance-${var.env}"
  description = "RDS cloud-pratica instance main host"
}

resource "aws_secretsmanager_secret" "db_user_operator" {
  name        = "cp-db-user-operator-${var.env}"
  description = "DB user for main instance operator"
}

resource "aws_secretsmanager_secret" "db_user_slack_metrics" {
  name        = "cp-db-user-slack-metrics-${var.env}"
  description = "DB user for slack metrics"
}
