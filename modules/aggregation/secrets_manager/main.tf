# valueはコンソールから入れるので、ここでは箱だけ登録する
resource "aws_secretsmanager_secret" "db_main" {
  name        = "cp-db-main-${var.env}"
  description = "RDS cloud-pratica instance main"
}
