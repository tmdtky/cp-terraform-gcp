data "aws_eks_cluster" "cloud_pratica" {
  name = "cloud-pratica-${var.env}"
}

data "tls_certificate" "cp_oidc" {
  url = data.aws_eks_cluster.cloud_pratica.identity[0].oidc[0].issuer
}

resource "aws_iam_openid_connect_provider" "cp_oidc" {
  client_id_list  = ["sts.amazonaws.com"]
  url             = data.aws_eks_cluster.cloud_pratica.identity[0].oidc[0].issuer
  thumbprint_list = [data.tls_certificate.cp_oidc.certificates[0].sha1_fingerprint]
}

resource "aws_eks_pod_identity_association" "cp_eso" {
  cluster_name    = data.aws_eks_cluster.cloud_pratica.name
  namespace       = "external-secrets"
  service_account = "external-secrets-operator-sa"
  role_arn        = var.cloud_pratica.eso_role_arn
}

resource "aws_eks_pod_identity_association" "cp_db_migrator" {
  cluster_name    = data.aws_eks_cluster.cloud_pratica.name
  namespace       = "app"
  service_account = "db-migrator-sa"
  role_arn        = var.cloud_pratica.db_migrator_role_arn
}
