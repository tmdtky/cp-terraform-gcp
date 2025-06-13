# valueはコンソールから入れるので、ここでは箱だけ登録する
resource "aws_secretsmanager_secret" "db_main_instance" {
  name        = "db-main-instance-${var.env}"
  description = "RDS cloud-pratica main instance"
}

resource "aws_secretsmanager_secret" "argocd_github_private_key" {
  name        = "argocd-github-private-key-${var.env}"
  description = "GitHub private key for Argo CD"
}

resource "aws_secretsmanager_secret" "argocd_github_oidc" {
  name        = "argocd-github-oidc-${var.env}"
  description = "GitHub OIDC for Argo CD"
}

resource "aws_secretsmanager_secret" "grafana_github_oidc" {
  name        = "grafana-github-oidc-${var.env}"
  description = "GitHub OIDC for Grafana"
}
