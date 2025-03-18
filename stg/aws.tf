module "route53_cloud_pratica_com" {
  source    = "../modules/aws/route53_unit"
  zone_name = local.base_host
  records = [
    // Slack Metrics Client
    {
      name = "sm.${local.base_host}"
      type = "A"
      alias = {
        zone_id                = module.cloudfront.zone_id_us_east_1
        name                   = "d385exey42ru4.cloudfront.net." // TODO: cloudfrontをimportしたら変数にする
        evaluate_target_health = false
      }
    },
    // Slack Metrics API
    {
      name = "sm-api.${local.base_host}"
      type = "A"
      alias = {
        zone_id                = module.alb.zone_id_ap_northeast_1
        name                   = "dualstack.${module.alb.dns_name_main}"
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

module "elastic_ip" {
  source             = "../modules/aws/elastic_ip"
  env                = local.env
  nat_1a_instance_id = module.ec2.id_nat_1a
}

module "security_group" {
  source = "../modules/aws/security_group"
  env    = local.env
  vpc_id = module.vpc.id_cloud_pratica
  private_subnet_cidr_blocks = [
    module.subnet.cidr_block_private_1a,
    module.subnet.cidr_block_private_1c,
  ]
}

module "s3" {
  source = "../modules/aws/s3"
  env    = local.env
}

module "secrets_manager" {
  source = "../modules/aws/secrets_manager"
  env    = local.env
}

module "parameter_store" {
  source = "../modules/aws/parameter_store"
  env    = local.env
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
  allowed_power_user_account_ids = [
    "481665114601", // ゆうすけ
    "061039761612", // suzuki shinnosuke
    "050752654807", // Masahiro Nakamura
    "209479291256", // Yota K
    "746669215874", // ミツ
    "820242933554", // Ryosuke
    "678817682303", // たいち
  ]
  // AdministratorAccessロールにアクセスできるアカウントID
  allowed_administrator_account_ids = [
    "711387113550", // fukami shogo
  ]
  // Github Actions OIDC Provider
  oidc_github_actions_arn = module.oidc_github_actions.github_actions_arn
}

module "ec2" {
  env              = local.env
  source           = "../modules/aws/ec2"
  public_subnet_id = module.subnet.id_public_1a
  bastion = {
    iam_instance_profile = module.iam_role.instance_profile_cp_bastion
    security_group_id    = module.security_group.id_bastion
  }
  nat_1a = {
    iam_instance_profile = module.iam_role.instance_profile_cp_nat
    security_group_id    = module.security_group.id_nat
  }
}

module "ecr" {
  source = "../modules/aws/ecr"
  env    = local.env
}

module "acm_cloud_pratica_com_ap_northeast_1" {
  source      = "../modules/aws/acm_unit"
  domain_name = "*.stg.cloud-pratica.com"
  providers = {
    aws = aws
  }
}

module "acm_cloud_pratica_com_us_east_1" {
  source      = "../modules/aws/acm_unit"
  domain_name = "*.stg.cloud-pratica.com"
  providers = {
    aws = aws.us_east_1
  }
}

# # ref: https://registry.terraform.io/modules/terraform-aws-modules/cloudfront/aws/latest
# module "cloudfront_kirara" {
#   source                       = "terraform-aws-modules/cloudfront/aws"
#   aliases                      = []
#   comment                      = "cp-kirara-${local.env}"
#   is_ipv6_enabled              = false
#   price_class                  = "PriceClass_200"
#   retain_on_delete             = false
#   wait_for_deployment          = true
#   create_origin_access_control = false
#   origin = {
#     s3_kirara = {
#       origin_id          = module.s3.kirara.s3_bucket_id
#       domain_name        = module.s3.kirara.s3_bucket_bucket_regional_domain_name
#       condition_attempts = 3
#       connection_timeout = 10
#     }
#   }

#   default_cache_behavior = {
#     target_origin_id         = module.s3.kirara.s3_bucket_id
#     viewer_protocol_policy   = "https-only"
#     cache_policy_id          = "08627262-05a9-4f76-9ded-b50ca2e3a84f" # Managed-Elemental-MediaPackage
#     origin_request_policy_id = "59781a5b-3903-41f3-afcb-af62929ccde1" # CORS-CustomOrigin
#     use_forwarded_values     = false

#     allowed_methods = ["GET", "HEAD"]
#     cached_methods  = ["GET", "HEAD"]
#     compress        = true
#   }
# }

module "rds_cp" {
  source               = "../modules/aws/rds_unit"
  env                  = local.env
  identifier           = "cloud-pratica-${local.env}"
  db_name              = "slack_metrics"
  family               = "postgres16"
  engine_version       = "16.3"
  instance_class       = "db.t3.micro"
  subnet_group_name    = "cp-db-subnet-group-${local.env}"
  parameter_group_name = "cp-db-parameter-group-${local.env}"
  security_group_ids   = [module.security_group.id_rds]
  private_subnet_ids   = local.private_subnet_ids
}

module "ecs_cloud_pratica_backend" {
  source = "../modules/aws/ecs_unit"
  env    = local.env
  cluster = {
    name                      = "cloud-pratica-backend-${local.env}"
    enable_container_insights = false
  }
  services = [
    {
      name            = "slack-metrics-api-${local.env}"
      launch_type     = "FARGATE_SPOT"
      desired_count   = 1
      task_definition = module.ecs_task_definition.arn_slack_metrics_api
      load_balancers = [
        {
          container_name   = "api"
          container_port   = 8080
          target_group_arn = module.target_group.arn_slack_metrics_api
        }
      ]
      security_groups        = [module.security_group.id_slack_metrics_backend]
      subnets                = local.private_subnet_ids
      enable_execute_command = true
      auto_scaling = {
        min_capacity = 1
        max_capacity = 2
        cpu = {
          target_value = 70
        }
        memory = {
          target_value = 70
        }
      }
    }
  ]
}

module "alb" {
  source = "../modules/aws/alb"
  env    = local.env
  main = {
    security_group_ids = [module.security_group.id_alb_cp]
    subnet_ids = [
      module.subnet.id_public_1a,
      module.subnet.id_public_1c,
    ]
    certificate_arn                    = module.acm_cloud_pratica_com_ap_northeast_1.arn
    target_group_arn_slack_metrics_api = module.target_group.arn_slack_metrics_api
    slack_metrics_api_host             = local.slack_metrics_api_host
  }
}

module "target_group" {
  source = "../modules/aws/target_group"
  env    = local.env
  vpc_id = module.vpc.id_cloud_pratica
}

module "ses" {
  source = "../modules/aws/ses"
  env    = local.env
  cloud_pratica = {
    domain = "${local.env}.cloud-pratica.com"
  }
}

module "event_bridge_scheduler" {
  source             = "../modules/aws/event_bridge_scheduler"
  env                = local.env
  private_subnet_ids = local.private_subnet_ids
  slack_metrics = {
    iam_role_arn                             = module.iam_role.role_arn_cp_scheduler_slack_metrics
    ecs_cluster_arn                          = module.ecs_cloud_pratica_backend.cluster_arn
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
    ecs_cluster_arn_cloud_pratica = module.ecs_cloud_pratica_backend.cluster_arn
  }
}

module "sqs" {
  source     = "../modules/aws/sqs"
  env        = local.env
  account_id = local.account_id
}

module "cloudfront" {
  source = "../modules/aws/cloudfront"
}

module "ecs_task_definition" {
  source                               = "../modules/aws/ecs_task_definition"
  env                                  = local.env
  ecr_url_slack_metrics                = "${module.ecr.url_slack_metrics}:2fef31f"
  ecr_url_db_migrator                  = "${module.ecr.url_db_migrator}:2fef31f"
  ecs_task_execution_role_arn          = module.iam_role.role_arn_ecs_task_execution
  ecs_task_role_arn_slack_metrics      = module.iam_role.role_arn_cp_slack_metrics_backend
  ecs_task_role_arn_db_migrator        = module.iam_role.role_arn_cp_db_migrator
  secrets_manager_arn_db_main_instance = module.secrets_manager.arn_db_main_instance
  arn_cp_config_bucket                 = module.s3.arn_cp_config_bucket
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
  }
}
