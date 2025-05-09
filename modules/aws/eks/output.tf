output "cp_cluster_security_group_id" {
  value = data.aws_eks_cluster.cloud_pratica.vpc_config[0].cluster_security_group_id
}

# output "cp_oidc_provider_arn" {
#   value = local.oidc_provider_url
# }

# locals {
#   oidc_provider_url = replace(data.aws_eks_cluster.cloud_pratica.identity[0].oidc[0].issuer, "https://", "")
#   oidc_provider_arn = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/${local.oidc_provider_url}"
# }
