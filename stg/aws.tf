module "route53_cloud_pratica_com" {
  source    = "../modules/aws/route53_unit"
  zone_name = local.base_host
  records = [
    // Slack Metrics Client
    {
      name = local.slack_metrics_host
      type = "A"
      alias = {
        zone_id                = module.cloudfront.zone_id_us_east_1
        name                   = module.cloudfront.domain_name_slack_metrics
        evaluate_target_health = false
      }
    },
    // Slack Metrics API
    # MEMO: コスト削減のため一時的に削除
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
    // Datadogコースで使用
    # MEMO: コスト削減のため一時的に削除
    # {
    #   name = local.cost_api_host
    #   type = "A"
    #   alias = {
    #     zone_id                = module.alb.zone_id_ap_northeast_1
    #     name                   = "dualstack.${module.alb.dns_name_cloud_pratica}"
    #     evaluate_target_health = true
    #   }
    # }
  ]
  ses = {
    enable      = true
    dkim_tokens = module.ses.dkim_tokens_cloud_pratica
  }
}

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
  source                   = "../modules/aws/route_table"
  env                      = local.env
  vpc_id                   = module.vpc.id_cloud_pratica
  internet_gateway_id      = module.internet_gateway.id_cloud_pratica
  nat_network_interface_id = module.ec2.network_interface_id_nat_1a
  private_subnet_ids       = local.private_subnet_ids
  public_subnet_ids        = local.public_subnet_ids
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
    // MEMO: 循環参照を防ぐために、cloudfrontを作成後に引数を渡す
    cloudfront_distribution_arn = module.cloudfront.arn_slack_metrics
  }
  kirara = {
    // MEMO: 循環参照を防ぐために、cloudfrontを作成後に引数を渡す
    cloudfront_distribution_arn = module.cloudfront.arn_kirara
  }
}

module "secrets_manager" {
  source                           = "../modules/aws/secrets_manager"
  env                              = local.env
  enable_argocd_github_private_key = false
  enable_argocd_github_oidc        = false
  enable_grafana_github_oidc       = false
  enable_db_slack_metrics          = false
  enable_datadog_keys              = false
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

module "oidc_github_actions" {
  source = "../modules/aws/oidc_github_actions"
}

module "iam_role" {
  source     = "../modules/aws/iam_role"
  env        = local.env
  region     = local.region
  account_id = local.account_id
  // ReadOnlyAccessロールにアクセスできるアカウントID
  allowed_read_only_account_ids = []
  // PowerUserAccessロールにアクセスできるアカウントID
  allowed_power_user_account_ids = local.allowed_power_user_account_ids
  // AdministratorAccessロールにアクセスできるアカウントID
  allowed_administrator_account_ids = [
    "711387113550", // fukami shogo
  ]
  // Github Actions OIDC Provider
  oidc_github_actions_arn = module.oidc_github_actions.github_actions_arn
  // MEMO: コスト削減のため削除しておく
  # datadog_aws_integration_external_id = module.datadog_aws_integration.external_id
}

module "ec2" {
  env              = local.env
  source           = "../modules/aws/ec2"
  public_subnet_id = module.subnet.id_public_1a
  bastion = {
    iam_instance_profile = module.iam_role.instance_profile_cp_bastion
    security_group_id    = module.security_group.id_bastion
    volume_size          = 8
  }
  nat_1a = {
    iam_instance_profile = module.iam_role.instance_profile_cp_nat
    security_group_id    = module.security_group.id_nat
    volume_size          = 8
  }
}

module "ecr" {
  source = "../modules/aws/ecr"
  env    = local.env
}

module "acm_cloud_pratica_com_ap_northeast_1" {
  source      = "../modules/aws/acm_unit"
  domain_name = "*.${local.base_host}"
  region      = "ap-northeast-1"
}

module "acm_cloud_pratica_com_us_east_1" {
  source      = "../modules/aws/acm_unit"
  domain_name = "*.${local.base_host}"
  region      = "us-east-1"
}

module "rds_cp" {
  source                              = "../modules/aws/rds_unit"
  identifier                          = "cloud-pratica-${local.env}"
  db_name                             = "slack_metrics"
  family                              = "postgres18"
  engine_version                      = "18.1"
  instance_class                      = "db.t3.micro"
  subnet_group_name                   = "cp-db-subnet-group-${local.env}"
  parameter_group_name                = "cp-db-parameter-group-postgres18-${local.env}"
  security_group_ids                  = [module.security_group.id_rds]
  private_subnet_ids                  = local.private_subnet_ids
  iam_database_authentication_enabled = true // AWS 応用コースでtrueにする。
}

module "ecs" {
  source = "../modules/aws/ecs"
  env    = local.env
  // cloud-pratica-backendクラスター
  slack_metrics_api = {
    name                   = "slack-metrics-api-${local.env}"
    task_definition        = module.ecs_task_definition.arn_slack_metrics_api
    enable_execute_command = true
    capacity_provider      = "FARGATE_SPOT"
    target_group_arn       = module.target_group.arn_slack_metrics_api
    security_group_ids     = [module.security_group.id_slack_metrics_backend]
    subnet_ids             = local.private_subnet_ids
  }
  // MEMO: Datadogコースで使用
  # cost_api = {
  #   task_definition    = module.ecs_task_definition.arn_cost_api
  #   capacity_provider  = "FARGATE_SPOT"
  #   target_group_arn   = module.target_group.arn_cost_api
  #   security_group_ids = [module.security_group.id_cost_api]
  #   subnet_ids         = local.private_subnet_ids
  # }
}

# MEMO: コスト削減のため一時的に削除
# module "alb" {
#   source = "../modules/aws/alb"
#   env    = local.env
#   cloud_pratica = {
#     security_group_ids                 = [module.security_group.id_alb_cp]
#     subnet_ids                         = local.public_subnet_ids
#     certificate_arn                    = module.acm_cloud_pratica_com_ap_northeast_1.arn
#     target_group_arn_slack_metrics_api = module.target_group.arn_slack_metrics_api
#     slack_metrics_api_host             = local.slack_metrics_api_host
#     // MEMO: Datadogコースで使用
#     target_group_arn_cost_api = module.target_group.arn_cost_api
#     cost_api_host             = local.cost_api_host
#   }
# }

module "target_group" {
  source = "../modules/aws/target_group"
  env    = local.env
  vpc_id = module.vpc.id_cloud_pratica
}

module "ses" {
  source = "../modules/aws/ses"
  env    = local.env
  cloud_pratica = {
    domain = local.base_host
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
      module.ec2.id_bastion,
      module.ec2.id_nat_1a,
    ]
    ecs_cluster_arn_cloud_pratica_backend = module.ecs.ecs_cluster_arn_cloud_pratica_backend
  }
  slack_metrics_v2 = {
    job_queue_arn      = module.batch.job_queue_arn_slack_metrics
    job_definition_arn = module.batch.job_definition_arn_slack_metrics
  }
  slack_metrics_v3 = {
    lambda_arn = module.lambda.arn_slack_metrics_batch
  }
}

module "sqs" {
  source     = "../modules/aws/sqs"
  env        = local.env
  account_id = local.account_id
}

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

module "ecs_task_definition" {
  source                                            = "../modules/aws/ecs_task_definition"
  env                                               = local.env
  ecr_url_slack_metrics                             = "${module.ecr.url_slack_metrics}:2fef31f"
  ecr_url_db_migrator                               = "${module.ecr.url_db_migrator}:2fef31f"
  ecr_url_practice_ecs_calculate                    = "${module.ecr.url_practice_ecs_calculate}:865c2d2"
  ecr_url_media_compressor_compress_video           = "${module.ecr.url_media_compressor_compress_video}:1d2f787"
  ecr_url_cost_aggregator                           = "${module.ecr.url_cost_aggregator}:35a3fa3"
  ecr_url_cost_provider                             = "${module.ecr.url_cost_provider}:8fdcfd5"
  ecs_task_execution_role_arn                       = module.iam_role.role_arn_ecs_task_execution
  ecs_task_role_arn_slack_metrics                   = module.iam_role.role_arn_cp_slack_metrics_backend
  ecs_task_role_arn_db_migrator                     = module.iam_role.role_arn_cp_db_migrator
  ecs_task_role_arn_practice_ecs_calculate          = module.iam_role.role_arn_practice_ecs_calculate
  ecs_task_role_arn_media_compressor_compress_video = module.iam_role.role_arn_media_compressor_compress_video
  ecs_task_role_arn_cost_api                        = module.iam_role.role_arn_cost_api
  secrets_manager_arn_db_main_instance              = module.secrets_manager.arn_db_main_instance
  secrets_manager_arn_datadog_keys                  = module.secrets_manager.arn_datadog_keys
  arn_cp_config_bucket                              = module.s3.arn_cp_config_bucket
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
    practice_ecs_calculate = {
      cpu    = 256
      memory = 512
    }
    media_compressor_compress_video = {
      cpu    = 2048
      memory = 4096
    }
    cost_api = {
      cpu    = 512
      memory = 1024
    }
  }
}

# MEMO: コスト削減のため削除
# module "eks" {
#   source             = "../modules/aws/eks"
#   env                = local.env
#   private_subnet_ids = local.private_subnet_ids
#   cloud_pratica = {
#     cluster_role_arn        = module.iam_role.role_arn_cp_k8s_cluster
#     node_role_arn           = module.iam_role.role_arn_cp_k8s_node
#     node_instance_type      = "t3.large"
#     node_capacity_type      = "SPOT"
#     node_desired_count      = 1
#     ebs_csi_driver_role_arn = module.iam_role.role_arn_cp_k8s_ebs_csi_driver
#   }
# }

# MEMO: コスト削減のため削除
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

module "lambda" {
  source                             = "../modules/aws/lambda"
  env                                = local.env
  aws_account_id                     = local.account_id
  private_subnet_ids                 = local.private_subnet_ids
  slack_bot_token                    = module.parameter_store.slack_bot_token
  media_compressor_state_machine_arn = "arn:aws:states:ap-northeast-1:${local.account_id}:stateMachine:media-compressor-${local.env}"
  practice_lambda_calculate = {
    role_arn  = module.iam_role.role_arn_practice_lambda_calculate
    image_uri = "${module.ecr.url_practice_lambda_calculate}:b7771ec"
  }
  media_compressor_compress_image = {
    role_arn  = module.iam_role.role_arn_media_compressor_compress_image
    image_uri = "${module.ecr.url_media_compressor_compress_image}:611c5f4"
  }
  media_compressor_notify_result = {
    role_arn  = module.iam_role.role_arn_media_compressor_notify_result
    image_uri = "${module.ecr.url_media_compressor_notify_result}:1ce0a81"
  }
  media_compressor_invoker = {
    role_arn            = module.iam_role.role_arn_media_compressor_invoker
    image_uri           = "${module.ecr.url_media_compressor_invoker}:67210a6"
    trigger_bucket_name = "cp-media-compressor-${local.env}"
  }
  slack_metrics = {
    role_arn          = module.iam_role.role_arn_slack_metrics_lambda
    image_uri         = "${module.ecr.url_slack_metrics_lambda}:c6c8f05"
    security_group_id = module.security_group.id_slack_metrics_lambda
    api_gateway_id    = module.api_gateway.id_slack_metrics
    sqs_arn           = module.sqs.arn_slack_metrics
  }
  firehose_cwlogs_transformer = {
    role_arn  = module.iam_role.role_arn_firehose_cwlogs_transformer
    image_uri = "${module.ecr.url_firehose_cwlogs_transformer}:d6d6fe2"
  }
}

module "step_functions" {
  source             = "../modules/aws/step_functions"
  env                = local.env
  aws_account_id     = local.account_id
  private_subnet_ids = local.private_subnet_ids
  media_compressor = {
    role_arn                         = module.iam_role.role_arn_step_functions_media_compressor
    compress_video_security_group_id = module.security_group.id_media_compressor_compress_video
  }
}

module "batch" {
  source                    = "../modules/aws/batch"
  env                       = local.env
  private_subnet_ids        = local.private_subnet_ids
  default_security_group_id = module.security_group.id_batch
}

module "api_gateway" {
  source               = "../modules/aws/api_gateway"
  env                  = local.env
  main_certificate_arn = module.acm_cloud_pratica_com_ap_northeast_1.arn
  slack_metrics = {
    lambda_invoke_arn     = module.lambda.invoke_arn_slack_metrics_api
    domain_name           = "sm-api-v4.${local.base_host}"
    cognito_user_pool_arn = module.cognito.user_pool_arn_slack_metrics
    deploy_version        = "5" // API Gatewayのデプロイを行う場合はこの値をインクリメントする
  }
}

module "cognito" {
  source = "../modules/aws/cognito"
  env    = local.env
}

# コスト削減のため、コメントアウト
# module "rds_proxy" {
#   source = "../modules/aws/rds_proxy"
#   env    = local.env
#   cloud_pratica = {
#     iam_role_arn        = module.iam_role.role_arn_cp_rds_proxy
#     security_group_id   = module.security_group.id_cp_rds_proxy
#     private_subnet_ids  = local.private_subnet_ids
#     secrets_manager_arn = module.secrets_manager.arn_db_slack_metrics
#   }
# }

# module "waf" {
#   source = "../modules/aws/waf"
#   env    = local.env
#   system_maintenance = {
#     enabled = true
#     ip_sets = [
#       "114.69.148.224/32", // ryoma home
#     ]
#     end_time = "2025年8月5日 03:00（JST）"
#   }
# }

module "firehose" {
  source = "../modules/aws/firehose"
  env    = local.env
  slack_metrics_audit_log = {
    destination_bucket_arn        = module.s3.arn_cp_audit_log_bucket
    role_arn                      = module.iam_role.role_arn_firehose_audit_log
    record_transformer_lambda_arn = module.lambda.arn_firehose_cwlogs_transformer
  }
}

module "cloudwatch_log_group" {
  source = "../modules/aws/cloudwatch_log_group"
  env    = local.env
  lambda_slack_metrics_api = {
    subscription_filter_iam_role_arn    = module.iam_role.role_arn_logs_lambda_slack_metrics_api
    subscription_filter_destination_arn = module.firehose.arn_audit_log_slack_metrics
  }
}

module "glue" {
  source                          = "../modules/aws/glue"
  env                             = local.env
  aws_account_id                  = local.account_id
  iam_role_name_crawler_audit_log = module.iam_role.role_name_glue_crawler_audit_log
}

module "athena" {
  source = "../modules/aws/athena"
  primary = {
    s3_bucket_url = module.s3.bucket_name_cp_athena_query_result
  }
}

module "sns" {
  source     = "../modules/aws/sns"
  env        = local.env
  account_id = local.account_id
}

// 旧AWS Chatbot
module "amazon_q_chat" {
  source                      = "../modules/aws/amazon_q_chat"
  env                         = local.env
  slack_team_id               = local.slack_team_id
  iam_role_arn_amazon_q_slack = module.iam_role.role_arn_amazon_q_slack
  ntf_alarm = {
    slack_channel_id = local.slack_channel_ids.ntf_alarm
    sns_topic_arns   = [module.sns.topic_arn_ntf_alarm]
  }
}

module "cloudwatch_alarm" {
  source                  = "../modules/aws/cloudwatch_alarm"
  env                     = local.env
  sns_topic_arn_ntf_alarm = module.sns.topic_arn_ntf_alarm
}
