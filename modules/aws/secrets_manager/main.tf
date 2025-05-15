# valueはコンソールから入れるので、ここでは箱だけ登録する
resource "aws_secretsmanager_secret" "db_main_instance" {
  name        = "db-main-instance-${var.env}"
  description = "RDS cloud-pratica main instance"
}

resource "aws_secretsmanager_secret" "argocd_github_auth" {
  name        = "argocd-github-auth-${var.env}"
  description = "GitHub auth for ArgoCD"
}
