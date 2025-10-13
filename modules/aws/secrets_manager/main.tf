# valueはコンソールから入れるので、ここでは箱だけ登録する
resource "aws_secretsmanager_secret" "db_main_instance" {
  name        = "db-main-instance-${var.env}"
  description = "RDS cloud-pratica main instance"
}

resource "aws_secretsmanager_secret" "argocd_github_private_key" {
  count       = var.enable_argocd_github_private_key ? 1 : 0
  name        = "argocd-github-private-key-${var.env}"
  description = "GitHub private key for Argo CD"
}

resource "aws_secretsmanager_secret" "argocd_github_oidc" {
  count       = var.enable_argocd_github_oidc ? 1 : 0
  name        = "argocd-github-oidc-${var.env}"
  description = "GitHub OIDC for Argo CD"
}

resource "aws_secretsmanager_secret" "grafana_github_oidc" {
  count       = var.enable_grafana_github_oidc ? 1 : 0
  name        = "grafana-github-oidc-${var.env}"
  description = "GitHub OIDC for Grafana"
}

resource "aws_secretsmanager_secret" "db_slack_metrics" {
  count       = var.enable_db_slack_metrics ? 1 : 0
  name        = "db-slack-metrics-${var.env}"
  description = "DB credentials for Slack Metrics"
}

resource "aws_secretsmanager_secret" "datadog_keys" {
  count       = var.enable_datadog_keys ? 1 : 0
  name        = "datadog-keys-${var.env}"
  description = "Datadog credentials for Integration"
}
