resource "aws_eks_cluster" "cloud_pratica" {
  # クラスター設定
  name                          = "cloud-pratica-${var.env}"
  role_arn                      = var.cloud_pratica.cluster_role_arn
  bootstrap_self_managed_addons = false

  # Kubernetes バージョン設定
  version = "1.32"
  upgrade_policy {
    support_type = "STANDARD"
  }

  # クラスターアクセス
  access_config {
    # クラスター管理者アクセスを許可
    bootstrap_cluster_creator_admin_permissions = true
    # クラスター認証モード
    authentication_mode = "API"
  }

  # ARCゾーンシフト
  zonal_shift_config {
    enabled = false
  }

  # ネットワーキング
  vpc_config {
    subnet_ids              = var.private_subnet_ids
    public_access_cidrs     = ["0.0.0.0/0"]
    endpoint_private_access = true
    endpoint_public_access  = true
  }
  kubernetes_network_config {
    ip_family         = "ipv4"
    service_ipv4_cidr = "172.20.0.0/16"
    elastic_load_balancing {
      enabled = false
    }
  }

  # コントロールプレーンのログ
  enabled_cluster_log_types = []
}

locals {
  eks_addons = {
    vpc-cni = {
      addon_version            = "v1.19.4-eksbuild.1"
      pod_identity_association = null
    }
    coredns = {
      addon_version            = "v1.11.4-eksbuild.10"
      pod_identity_association = null
    }
    kube-proxy = {
      addon_version            = "v1.32.3-eksbuild.7"
      pod_identity_association = null
    }
    aws-ebs-csi-driver = {
      addon_version = "v1.43.0-eksbuild.1"
      pod_identity_association = {
        service_account = "ebs-csi-controller-sa"
        role_arn        = var.cloud_pratica.ebs_csi_driver_role_arn
      }
    }
    eks-pod-identity-agent = {
      addon_version            = "v1.3.5-eksbuild.2"
      pod_identity_association = null
    }
  }
}

resource "aws_eks_addon" "cloud_pratica" {
  for_each      = local.eks_addons
  cluster_name  = aws_eks_cluster.cloud_pratica.name
  addon_name    = each.key
  addon_version = each.value.addon_version
  dynamic "pod_identity_association" {
    for_each = each.value.pod_identity_association != null ? [1] : []
    content {
      service_account = each.value.pod_identity_association.service_account
      role_arn        = each.value.pod_identity_association.role_arn
    }
  }
}

resource "aws_eks_node_group" "cloud_pratica" {
  cluster_name    = aws_eks_cluster.cloud_pratica.name
  node_group_name = "cp-app-${var.env}"
  node_role_arn   = var.cloud_pratica.node_role_arn

  subnet_ids = var.private_subnet_ids
  scaling_config {
    desired_size = 1
    min_size     = 0
    max_size     = 1
  }

  ami_type       = "AL2023_x86_64_STANDARD"
  capacity_type  = var.cloud_pratica.node_capacity_type
  instance_types = [var.cloud_pratica.node_instance_type]

  disk_size = 20

  # ノード自動修復を無効化
  update_config {
    max_unavailable = 1
  }
}
