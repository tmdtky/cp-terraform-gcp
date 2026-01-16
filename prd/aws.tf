module "vpc" {
  source = "../modules/aws/vpc"
  env    = local.env
}

module "subnet" {
  source = "../modules/aws/subnet"
  env    = local.env
  vpc_id = module.vpc.id_cloud_pratica
}

module "internet_gateway" {
  source = "../modules/aws/internet_gateway"
  env    = local.env
  vpc_id = module.vpc.id_cloud_pratica
}

module "route_table" {
  source              = "../modules/aws/route_table"
  env                 = local.env
  vpc_id              = module.vpc.id_cloud_pratica
  internet_gateway_id = module.internet_gateway.id_cloud_pratica
  # MEMO: コスト削減のため
  # nat_network_interface_id = module.ec2.network_interface_id_nat_1a
  private_subnet_ids = local.private_subnet_ids
  public_subnet_ids  = local.public_subnet_ids
}

module "security_group" {
  source                     = "../modules/aws/security_group"
  env                        = local.env
  vpc_id                     = module.vpc.id_cloud_pratica
  private_subnet_cidr_blocks = local.private_subnet_cidr_blocks
  # security_group_id_cp_k8s_cluster = module.eks.cp_cluster_security_group_id
}

module "s3" {
  source = "../modules/aws/s3"
  env    = local.env
  slack_metrics = {
    cloudfront_distribution_arn = module.cloudfront.arn_slack_metrics
  }
  kirara = {
    cloudfront_distribution_arn = module.cloudfront.arn_kirara
  }
}

module "ecr" {
  source = "../modules/aws/ecr"
  env    = local.env
}

module "sqs" {
  source     = "../modules/aws/sqs"
  env        = local.env
  account_id = local.account_id
}

module "oidc_github_actions" {
  source = "../modules/aws/oidc_github_actions"
}

module "iam_role" {
  source     = "../modules/aws/iam_role"
  env        = local.env
  region     = local.region
  account_id = local.account_id
  // ReadOnlyAccessロールにアクセスできるアカウントID
  allowed_read_only_account_ids = [
    "711387113550", // fukami shogo
  ]
  // PowerUserAccessロールにアクセスできるアカウントID
  allowed_power_user_account_ids = []
  // AdministratorAccessロールにアクセスできるアカウントID
  allowed_administrator_account_ids = []
  // Github Actions OIDC Provider
  oidc_github_actions_arn = module.oidc_github_actions.github_actions_arn
}

module "route53_cloud_pratica_com" {
  source    = "../modules/aws/route53_unit"
  zone_name = local.base_host
  records = [
    // Slack Metrics API
    # {
    #   name = local.slack_metrics_api_host
    #   type = "A"
    #   alias = {
    #     zone_id                = module.alb.zone_id_ap_northeast_1
    #     name                   = "dualstack.${module.alb.dns_name_cloud_pratica}"
    #     evaluate_target_health = true
    #   }
    # },
    {
      name = local.slack_metrics_host
      type = "A"
      alias = {
        zone_id                = module.cloudfront.zone_id_us_east_1
        name                   = module.cloudfront.domain_name_slack_metrics
        evaluate_target_health = true
      }
    },
    {
      name = local.static_kirara_host
      type = "A"
      alias = {
        zone_id                = module.cloudfront.zone_id_us_east_1
        name                   = module.cloudfront.domain_name_kirara
        evaluate_target_health = true
      }
    },
    // ACMの検証用
    {
      name   = module.acm_cloud_pratica_com_ap_northeast_1.validation_record_name
      values = [module.acm_cloud_pratica_com_ap_northeast_1.validation_record_value]
      type   = "CNAME"
      ttl    = "300"
    },
  ]
  ses = {
    enable      = true
    dkim_tokens = module.ses.dkim_tokens_cloud_pratica
  }
}

module "ses" {
  source = "../modules/aws/ses"
  env    = local.env
  cloud_pratica = {
    domain = local.base_host
  }
}

module "secrets_manager" {
  source = "../modules/aws/secrets_manager"
  env    = local.env
}

module "parameter_store" {
  source                                  = "../modules/aws/parameter_store"
  env                                     = local.env
  private_subnet_id_1a                    = module.subnet.id_private_1a
  private_subnet_id_1c                    = module.subnet.id_private_1c
  s3_arn_cp_config                        = module.s3.arn_cp_config_bucket
  aws_account_id                          = local.account_id
  target_group_arn_slack_metrics_api      = module.target_group.arn_slack_metrics_api
  security_group_id_slack_metrics_backend = module.security_group.id_slack_metrics_backend
  security_group_id_db_migrator           = module.security_group.id_db_migrator
}

module "acm_cloud_pratica_com_ap_northeast_1" {
  source      = "../modules/aws/acm_unit"
  domain_name = "*.${local.base_host}"
  providers = {
    aws = aws
  }
}

module "acm_cloud_pratica_com_us_east_1" {
  source      = "../modules/aws/acm_unit"
  domain_name = "*.${local.base_host}"
  providers = {
    aws = aws.us_east_1
  }
}

# MEMO: コスト削減のため
# module "ec2" {
#   env              = local.env
#   source           = "../modules/aws/ec2"
#   public_subnet_id = module.subnet.id_public_1a
#   bastion = {
#     ami_id               = "ami-052954b0d577f665a" // stg環境で構築した踏み台サーバのAMI ID
#     iam_instance_profile = module.iam_role.instance_profile_cp_bastion
#     security_group_id    = module.security_group.id_bastion
#   }
#   nat_1a = {
#     ami_id               = "ami-0a50dfac35bfffc3c" // stg環境で構築したNATインスタンスのAMI ID
#     iam_instance_profile = module.iam_role.instance_profile_cp_nat
#     security_group_id    = module.security_group.id_nat
#   }
# }

# module "rds_cp" {
#   source               = "../modules/aws/rds_unit"
#   identifier           = "cloud-pratica-${local.env}"
#   db_name              = "slack_metrics"
#   family               = "postgres16"
#   engine_version       = "16.3"
#   instance_class       = "db.t3.micro"
#   subnet_group_name    = "cp-db-subnet-group-${local.env}"
#   parameter_group_name = "cp-db-parameter-group-${local.env}"
#   security_group_ids   = [module.security_group.id_rds]
#   private_subnet_ids   = local.private_subnet_ids
# }

module "ecs" {
  source = "../modules/aws/ecs"
  env    = local.env
  // cloud-pratica-backendクラスター
  slack_metrics_api = {
    name                   = "slack-metrics-api-${local.env}"
    task_definition        = module.ecs_task_definition.arn_slack_metrics_api
    enable_execute_command = false
    capacity_provider      = "FARGATE_SPOT"
    target_group_arn       = module.target_group.arn_slack_metrics_api
    security_group_ids     = [module.security_group.id_slack_metrics_backend]
    subnet_ids             = local.private_subnet_ids
  }
}

module "ecs_task_definition" {
  source                                            = "../modules/aws/ecs_task_definition"
  env                                               = local.env
  ecr_url_slack_metrics                             = "${module.ecr.url_slack_metrics}:727a1cf"
  ecr_url_db_migrator                               = "${module.ecr.url_db_migrator}:643b165"
  ecr_url_practice_ecs_calculate                    = "${module.ecr.url_practice_ecs_calculate}:865c2d2"
  ecr_url_media_compressor_compress_video           = "${module.ecr.url_media_compressor_compress_video}:611c5f4"
  ecr_url_cost_aggregator                           = "${module.ecr.url_cost_aggregator}:35a3fa3"
  ecr_url_cost_provider                             = "${module.ecr.url_cost_provider}:8fdcfd5"
  ecs_task_execution_role_arn                       = module.iam_role.role_arn_ecs_task_execution
  ecs_task_role_arn_slack_metrics                   = module.iam_role.role_arn_cp_slack_metrics_backend
  ecs_task_role_arn_db_migrator                     = module.iam_role.role_arn_cp_db_migrator
  ecs_task_role_arn_practice_ecs_calculate          = module.iam_role.role_arn_practice_ecs_calculate
  ecs_task_role_arn_media_compressor_compress_video = module.iam_role.role_arn_media_compressor_compress_video
  ecs_task_role_arn_cost_api                        = module.iam_role.role_arn_cost_api
  secrets_manager_arn_db_main_instance              = module.secrets_manager.arn_db_main_instance
  // MEMO: コスト削減のためSecrets Managerを削除しているので、db-main-instanceを仮置き
  secrets_manager_arn_datadog_keys = module.secrets_manager.arn_db_main_instance
  arn_cp_config_bucket             = module.s3.arn_cp_config_bucket
  ecs_task_specs = {
    slack_metrics_api = {
      cpu    = 256
      memory = 512
    }
    slack_metrics_batch = {
      cpu    = 256
      memory = 512
    }
    db_migrator = {
      cpu    = 256
      memory = 512
    }
    // AWS 応用コースで使用
    practice_ecs_calculate = {
      cpu    = 256
      memory = 512
    }
    media_compressor_compress_video = {
      cpu    = 2048
      memory = 4096
    }
    // Datadogコースで使用
    cost_api = {
      cpu    = 512
      memory = 1024
    }
  }
}

module "event_bridge_scheduler" {
  source             = "../modules/aws/event_bridge_scheduler"
  env                = local.env
  private_subnet_ids = local.private_subnet_ids
  slack_metrics = {
    iam_role_arn                             = module.iam_role.role_arn_cp_scheduler_slack_metrics
    ecs_cluster_arn                          = module.ecs.ecs_cluster_arn_cloud_pratica_backend
    ecs_task_definition_arn_without_revision = module.ecs_task_definition.arn_without_revision_slack_metrics_batch
    security_group_id                        = module.security_group.id_slack_metrics_backend
  }
  cost_cutter = {
    enable       = true
    iam_role_arn = module.iam_role.role_arn_cp_scheduler_cost_cutter
    ec2_instance_ids = [
      # module.ec2.id_bastion,
      # module.ec2.id_nat_1a,
    ]
    ecs_cluster_arn_cloud_pratica_backend = module.ecs.ecs_cluster_arn_cloud_pratica_backend
  }
}

module "target_group" {
  source = "../modules/aws/target_group"
  env    = local.env
  vpc_id = module.vpc.id_cloud_pratica
}

# MEMO: コスト削減のため
# module "alb" {
#   source = "../modules/aws/alb"
#   env    = local.env
#   cloud_pratica = {
#     security_group_ids                 = [module.security_group.id_alb_cp]
#     subnet_ids                         = local.public_subnet_ids
#     certificate_arn                    = module.acm_cloud_pratica_com_ap_northeast_1.arn
#     target_group_arn_slack_metrics_api = module.target_group.arn_slack_metrics_api
#     slack_metrics_api_host             = local.slack_metrics_api_host
#   }
# }

module "cloudfront" {
  source = "../modules/aws/cloudfront"
  env    = local.env
  slack_metrics = {
    aliases             = ["sm.${local.base_host}"]
    acm_certificate_arn = module.acm_cloud_pratica_com_us_east_1.arn
    amplify_domain_name = local.amplify_domain_name_slack_metrics
    s3_domain_name      = module.s3.domain_name_slack_metrics
  }
  kirara = {
    aliases             = ["static-kirara.${local.base_host}"]
    acm_certificate_arn = module.acm_cloud_pratica_com_us_east_1.arn
    s3_domain_name      = module.s3.domain_name_kirara
  }
}

# MEMO: コスト削減のため
# module "eks" {
#   source             = "../modules/aws/eks"
#   env                = local.env
#   private_subnet_ids = local.private_subnet_ids
#   cloud_pratica = {
#     cluster_role_arn        = module.iam_role.role_arn_cp_k8s_cluster
#     node_role_arn           = module.iam_role.role_arn_cp_k8s_node
#     node_instance_type      = "t3.large"
#     node_capacity_type      = "SPOT"
#     node_desired_count      = 2
#     ebs_csi_driver_role_arn = module.iam_role.role_arn_cp_k8s_ebs_csi_driver
#   }
# }

# MEMO: コスト削減のため
# module "eks_pod_identity" {
#   source       = "../modules/aws/eks_pod_identity_unit"
#   cluster_name = "cloud-pratica-${local.env}"
#   associations = [
#     {
#       namespace       = "app"
#       service_account = "db-migrator-sa"
#       role_arn        = module.iam_role.role_arn_cp_db_migrator
#     },
#     {
#       namespace       = "app"
#       service_account = "slack-metrics-sa"
#       role_arn        = module.iam_role.role_arn_cp_slack_metrics_backend
#     },
#     {
#       namespace       = "external-secrets"
#       service_account = "external-secrets-operator-sa"
#       role_arn        = module.iam_role.role_arn_cp_k8s_eso
#     },
#     {
#       namespace       = "kube-system"
#       service_account = "alb-controller-sa"
#       role_arn        = module.iam_role.role_arn_cp_k8s_alb_controller
#     },
#     {
#       namespace       = "argocd"
#       service_account = "argocd-image-updater-sa"
#       role_arn        = module.iam_role.role_arn_cp_argocd_image_updater
#     },
#     {
#       namespace       = "monitoring"
#       service_account = "log-transfer-sa"
#       role_arn        = module.iam_role.role_arn_cp_k8s_log_transfer
#     },
#     {
#       namespace       = "kube-system"
#       service_account = "ebs-csi-driver-sa"
#       role_arn        = module.iam_role.role_arn_cp_k8s_ebs_csi_driver
#     },
#   ]
# }
