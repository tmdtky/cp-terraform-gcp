variable "env" {
  type = string
}
variable "private_subnet_ids" {
  type = list(string)
}
variable "cloud_pratica" {
  type = object({
    cluster_role_arn     = string
    node_role_arn        = string
    node_instance_type   = string
    eso_role_arn         = string
    db_migrator_role_arn = string
  })
}

locals {
  addons = {
    "vpc-cni" = {
      version = "v1.19.2-eksbuild.1"
    }
    "kube-proxy" = {
      version = "v1.32.0-eksbuild.2"
    }
    "coredns" = {
      version = "v1.11.4-eksbuild.2"
    }
  }
}
