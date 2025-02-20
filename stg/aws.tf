module "route53_cloud_pratica_com" {
  source    = "../modules/aws/route53"
  zone_name = local.base_host
  records   = []
  ses = {
    enable      = true
    dkim_tokens = module.ses_cp.dkim_tokens
  }
}

module "vpc" {
  source         = "../modules/aws/vpc"
  vpc_name       = "cloud-pratica-${local.env}"
  vpc_cidr_block = local.vpc_ip_cloud_pratica
  subnets = [
    {
      name       = local.subnets.public_1a
      cidr_block = "10.0.0.0/18"
      az         = "ap-northeast-1a"
      is_public  = true
    },
    {
      name       = local.subnets.public_1c
      cidr_block = "10.0.64.0/18"
      az         = "ap-northeast-1c"
      is_public  = true
    },
    {
      name       = local.subnets.private_1a
      cidr_block = "10.0.128.0/18"
      az         = "ap-northeast-1a"
      is_public  = false
    },
    {
      name       = local.subnets.private_1c
      cidr_block = "10.0.192.0/18"
      az         = "ap-northeast-1c"
      is_public  = false
    },
  ]
}

module "internet_gateway" {
  source = "../modules/aws/internet_gateway"
  name   = "cp-igw-${local.env}"
  vpc_id = module.vpc.id
}
module "route_table_private" {
  source = "../modules/aws/route_table"
  name   = "cp-rtb-private-${local.env}"
  vpc_id = module.vpc.id
  subnet_ids = [
    module.vpc.subnet[local.subnets.private_1a].id,
    module.vpc.subnet[local.subnets.private_1c].id,
  ]
  routes = [
    {
      cidr_block           = "0.0.0.0/0"
      network_interface_id = module.ec2_nat_1a.network_interface_id
    },
  ]
}

module "route_table_public" {
  source = "../modules/aws/route_table"
  name   = "cp-rtb-public-${local.env}"
  vpc_id = module.vpc.id
  subnet_ids = [
    module.vpc.subnet[local.subnets.public_1a].id,
    module.vpc.subnet[local.subnets.public_1c].id,
  ]
  routes = [
    {
      cidr_block          = "0.0.0.0/0"
      internet_gateway_id = module.internet_gateway.id
    },
  ]
}

module "elastic_ip" {
  source             = "../modules/aws/elastic_ip"
  env                = local.env
  nat_1a_instance_id = module.ec2_nat_1a.id
}

module "security_group" {
  source = "../modules/aws/security_group"
  env    = local.env
  vpc_id = module.vpc.id
  private_subnets = [
    module.vpc.subnet[local.subnets.private_1a].cidr_block,
    module.vpc.subnet[local.subnets.private_1c].cidr_block,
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
  ]
  // AdministratorAccessロールにアクセスできるアカウントID
  allowed_administrator_account_ids = [
    "225989359336", // ぐらめる
    "711387113550", // fukami shogo
  ]
  // Github Actions OIDC Provider
  oidc_github_actions_arn = module.oidc_github_actions.github_actions_arn
}

module "ec2_bastion" {
  source               = "../modules/aws/ec2"
  name                 = "cp-bastion-${local.env}"
  subnet_id            = module.vpc.subnet[local.subnets.public_1a].id
  iam_instance_profile = module.iam_role.instance_profile_cp_bastion
  security_group_ids   = [module.security_group.id_bastion]
}

module "ec2_nat_1a" {
  source               = "../modules/aws/ec2"
  name                 = "cp-nat-1a-${local.env}"
  subnet_id            = module.vpc.subnet[local.subnets.public_1a].id
  iam_instance_profile = module.iam_role.instance_profile_cp_nat
  security_group_ids   = [module.security_group.id_nat]
  source_dest_check    = false
}

module "ecr" {
  source = "../modules/aws/ecr"
  env    = local.env
}

module "acm_cloud_pratica_com_ap_northeast_1" {
  source      = "../modules/aws/acm"
  domain_name = "*.stg.cloud-pratica.com"
  providers = {
    aws = aws
  }
}

module "acm_cloud_pratica_com_us_east_1" {
  source      = "../modules/aws/acm"
  domain_name = "*.stg.cloud-pratica.com"
  providers = {
    aws = aws.us-east-1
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
  source               = "../modules/aws/rds"
  env                  = local.env
  identifier           = "cloud-pratica-${local.env}"
  engine               = "postgres"
  family               = "postgres16"
  engine_version       = "16.3"
  instance_class       = "db.t3.micro"
  username             = "postgres"
  subnet_group_name    = "cp-db-subnet-group-${local.env}"
  parameter_group_name = "cp-db-parameter-group-${local.env}"
  security_group_ids   = [module.security_group.id_rds]
  private_subnet_ids   = local.private_subnet_ids
  multi_az             = false
}

module "ecs_cloud_pratica_backend" {
  source = "../modules/aws/ecs"
  env    = local.env
  cluster = {
    name                      = "cloud-pratica-backend-${local.env}"
    enable_container_insights = false
  }
  services = [
    {
      name            = "slack-metrics-api-${local.env}"
      task_definition = module.ecs_task_definition.arn_slack_metrics_api
      desired_count   = 1
      launch_type     = "FARGATE_SPOT"
      security_group_ids = [
        module.security_group.id_slack_metrics_backend
      ]
      subnet_ids = [
        module.vpc.subnet[local.subnets.private_1a].id,
        module.vpc.subnet[local.subnets.private_1c].id,
      ]
      deployment_minimum_healthy_percent = 100
      deployment_maximum_percent         = 200
      enable_execute_command             = true
      load_balancers = [
        {
          target_group_arn = module.target_group.arn_slack_metrics_api
          container_name   = "api"
          container_port   = 8080
        }
      ]
    }
  ]
}

module "ecs_task_definition" {
  source = "../modules/aws/ecs_task_definition"
  env    = local.env

  // ECS Task Specs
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

  // ECS Task Execution Role
  ecs_task_execution_role_arn = module.iam_role.role_arn_ecs_task_execution

  // ECR
  ecr_url_slack_metrics = "${module.ecr.url_slack_metrics}:${module.parameter_store.image_tag_slack_metrics}"
  ecr_url_db_migrator   = "${module.ecr.url_db_migrator}:${module.parameter_store.image_tag_db_migrator}"

  // ECS Task Role
  ecs_task_role_arn_slack_metrics = module.iam_role.role_arn_cp_slack_metrics_backend
  ecs_task_role_arn_db_migrator   = module.iam_role.role_arn_cp_db_migrator
  // S3
  arn_cp_config_bucket = module.s3.arn_cp_config_bucket

  // Secrets Manager for DB
  secrets_manager_arn_db_main_instance = module.secrets_manager.arn_db_main_instance
}

module "alb_cp" {
  source             = "../modules/aws/alb"
  name               = "cp-alb-${local.env}"
  env                = local.env
  security_group_ids = [module.security_group.id_alb_cp]
  subnet_ids = [
    module.vpc.subnet[local.subnets.public_1a].id,
    module.vpc.subnet[local.subnets.public_1c].id,
  ]
  // HTTPS Listener
  https_listener = {
    certificate_arn          = module.acm_cloud_pratica_com_ap_northeast_1.arn
    default_target_group_arn = module.target_group.arn_slack_metrics_api
    listener_rules           = []
  }
}

module "target_group" {
  source = "../modules/aws/target_group"
  env    = local.env
  vpc_id = module.vpc.id
}

module "ses_cp" {
  source                  = "../modules/aws/ses"
  env                     = local.env
  domain                  = "${local.env}.cloud-pratica.com"
  identifier              = "cp"
  mail_from_domain_prefix = "mail"
}

module "event_bridge_scheduler" {
  source                               = "../modules/aws/event_bridge_scheduler"
  env                                  = local.env
  private_subnet_ids                   = local.private_subnet_ids
  iam_role_arn_scheduler_slack_metrics = module.iam_role.role_arn_cp_scheduler_slack_metrics

  slack_metrics = {
    ecs_cluster_arn                          = module.ecs_cloud_pratica_backend.cluster_arn
    ecs_task_definition_arn_without_revision = module.ecs_task_definition.arn_without_revision_slack_metrics_batch
    security_group_id                        = module.security_group.id_slack_metrics_backend
  }
}
