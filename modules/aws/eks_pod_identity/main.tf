resource "aws_eks_pod_identity_association" "cp_eso" {
  cluster_name    = local.cluster_name_cp
  namespace       = "external-secrets"
  service_account = "external-secrets-operator-sa"
  role_arn        = var.eso_role_arn
}

resource "aws_eks_pod_identity_association" "cp_db_migrator" {
  cluster_name    = local.cluster_name_cp
  namespace       = "app"
  service_account = "db-migrator-sa"
  role_arn        = var.db_migrator_role_arn
}

resource "aws_eks_pod_identity_association" "cp_slack_metrics_backend" {
  cluster_name    = local.cluster_name_cp
  namespace       = "app"
  service_account = "slack-metrics-sa"
  role_arn        = var.slack_metrics_backend_role_arn
}
