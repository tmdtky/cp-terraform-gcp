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
