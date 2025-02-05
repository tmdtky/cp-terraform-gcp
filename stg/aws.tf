module "vpc" {
  source         = "../modules/aws/service/vpc"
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
  source = "../modules/aws/unit/internet_gateway"
  name   = "cp-igw-${local.env}"
  vpc_id = module.vpc.id
}

module "nat_1a" {
  source    = "../modules/aws/unit/nat"
  name      = "cp-nat-1a-${local.env}"
  subnet_id = module.vpc.subnet[local.subnets.public_1a].id
}

module "route_table_private" {
  source = "../modules/aws/unit/route_table"
  name   = "cp-rtb-private-${local.env}"
  vpc_id = module.vpc.id
  subnet_ids = [
    module.vpc.subnet[local.subnets.private_1a].id,
    module.vpc.subnet[local.subnets.private_1c].id,
  ]
  routes = [
    {
      cidr_block     = "0.0.0.0/0"
      nat_gateway_id = module.nat_1a.id
    },
  ]
}

module "route_table_public" {
  source = "../modules/aws/unit/route_table"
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

module "multiple_security_group" {
  source = "../modules/aws/multiple/security_group"
  env    = local.env
  vpc_id = module.vpc.id
}

module "multiple_s3" {
  source = "../modules/aws/multiple/s3"
  env    = local.env
}

module "multiple_secrets_manager" {
  source = "../modules/aws/multiple/secrets_manager"
  env    = local.env
}

module "multiple_parameter_store" {
  source = "../modules/aws/multiple/parameter_store"
  env    = local.env
}


module "oidc_github_actions" {
  source = "../modules/aws/custom/oidc_github_actions"
}

module "multiple_iam_role" {
  source     = "../modules/aws/multiple/iam_role"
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
  ]
  // AdministratorAccessロールにアクセスできるアカウントID
  allowed_administrator_account_ids = [
    "225989359336", // ぐらめる
  ]
  // SES Configuration Set
  cp_ses_configuration_set_arn = module.ses_cp.arn_ses_configuration_set
  // Github Actions OIDC Provider
  oidc_github_actions_arn = module.oidc_github_actions.github_actions_arn
}

module "ec2_bastion" {
  source               = "../modules/aws/unit/ec2"
  name                 = "cp-bastion-${local.env}"
  subnet_id            = module.vpc.subnet[local.subnets.public_1a].id
  iam_instance_profile = module.multiple_iam_role.instance_profile_cp_bastion
  security_group_ids = [
    module.multiple_security_group.id_bastion,
  ]
}

module "multiple_ecr" {
  source = "../modules/aws/multiple/ecr"
  env    = local.env
}

module "acm_cloud_pratica_com_ap_northeast_1" {
  source      = "../modules/aws/unit/acm"
  domain_name = "*.stg.cloud-pratica.com"
  providers = {
    aws = aws
  }
}

module "acm_cloud_pratica_com_us_east_1" {
  source      = "../modules/aws/unit/acm"
  domain_name = "*.stg.cloud-pratica.com"
  providers = {
    aws = aws.us-east-1
  }
}

module "route53_cloud_pratica_com" {
  source = "../modules/aws/unit/route53"
  domain = "${local.env}.cloud-pratica.com"
}

# # ref: https://registry.terraform.io/modules/terraform-aws-modules/cloudfront/aws/latest
module "cloudfront_kirara" {
  source                       = "terraform-aws-modules/cloudfront/aws"
  aliases                      = []
  comment                      = "cp-kirara-${local.env}"
  is_ipv6_enabled              = false
  price_class                  = "PriceClass_200"
  retain_on_delete             = false
  wait_for_deployment          = true
  create_origin_access_control = false
  origin = {
    s3_kirara = {
      origin_id          = module.multiple_s3.kirara.s3_bucket_id
      domain_name        = module.multiple_s3.kirara.s3_bucket_bucket_regional_domain_name
      condition_attempts = 3
      connection_timeout = 10
    }
  }

  default_cache_behavior = {
    target_origin_id         = module.multiple_s3.kirara.s3_bucket_id
    viewer_protocol_policy   = "https-only"
    cache_policy_id          = "08627262-05a9-4f76-9ded-b50ca2e3a84f" # Managed-Elemental-MediaPackage
    origin_request_policy_id = "59781a5b-3903-41f3-afcb-af62929ccde1" # CORS-CustomOrigin
    use_forwarded_values     = false

    allowed_methods = ["GET", "HEAD"]
    cached_methods  = ["GET", "HEAD"]
    compress        = true
  }
}

module "rds" {
  source               = "../modules/aws/service/rds"
  env                  = local.env
  identifier           = "cloud-pratica-${local.env}"
  engine               = "postgres"
  family               = "postgres16"
  engine_version       = "16.3"
  instance_class       = "db.t3.micro"
  username             = "postgres"
  subnet_group_name    = "cp-db-subnet-group-${local.env}"
  parameter_group_name = "cp-db-parameter-group-${local.env}"
  security_group_ids = [
    module.multiple_security_group.id_rds,
  ]
  private_subnet_ids = [
    module.vpc.subnet[local.subnets.private_1a].id,
    module.vpc.subnet[local.subnets.private_1c].id,
  ]
  multi_az = false
}

module "ecs_cloud_pratica_backend" {
  source = "../modules/aws/service/ecs"
  env    = local.env
  cluster = {
    name                      = "cloud-pratica-backend-${local.env}"
    enable_container_insights = true
  }
  services = [
    {
      name            = "slack-metrics-api-${local.env}"
      task_definition = module.multiple_ecs_task_definition.arn_slack_metrics
      desired_count   = 1
      launch_type     = "FARGATE_SPOT"
      security_group_ids = [
        module.multiple_security_group.id_slack_metrics_backend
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
          target_group_arn = module.multiple_target_group.arn_slack_metrics_api
          container_name   = "api"
          container_port   = 8080
        }
      ]
    }
  ]
}

module "multiple_ecs_task_definition" {
  source = "../modules/aws/multiple/ecs_task_definition"
  env    = local.env

  // ECS Task Specs
  ecs_task_specs = {
    slack_metrics = {
      cpu    = 256
      memory = 512
    }
    db_migrator = {
      cpu    = 256
      memory = 512
    }
  }

  // ECS Task Execution Role
  ecs_task_execution_role_arn = module.multiple_iam_role.role_arn_ecs_task_execution

  // ECR
  ecr_url_slack_metrics = "${module.multiple_ecr.url_slack_metrics}:${module.multiple_parameter_store.image_tag_slack_metrics}"
  ecr_url_db_migrator   = "${module.multiple_ecr.url_db_migrator}:${module.multiple_parameter_store.image_tag_db_migrator}"

  // ECS Task Role
  ecs_task_role_arn_slack_metrics = module.multiple_iam_role.role_arn_cp_slack_metrics_backend
  ecs_task_role_arn_db_migrator   = module.multiple_iam_role.role_arn_cp_db_migrator
  // S3
  arn_cp_config_bucket = module.multiple_s3.arn_cp_config_bucket

  // Secrets Manager for DB
  secrets_manager_arn_db_main_instance = module.multiple_secrets_manager.arn_db_main_instance
}

module "alb_cp" {
  source                 = "../modules/aws/custom/alb_cp"
  env                    = local.env
  host_slack_metrics_api = local.slack_metrics_api_host
  certificate_arn        = module.acm_cloud_pratica_com_ap_northeast_1.arn
  security_group_ids = [
    module.multiple_security_group.id_alb_cp
  ]
  subnet_ids = [
    module.vpc.subnet[local.subnets.public_1a].id,
    module.vpc.subnet[local.subnets.public_1c].id,
  ]
  target_group_arn_slack_metrics_api = module.multiple_target_group.arn_slack_metrics_api
}

module "multiple_target_group" {
  source = "../modules/aws/multiple/target_group"
  env    = local.env
  vpc_id = module.vpc.id
}

module "ses_cp" {
  source                  = "../modules/aws/custom/ses"
  region                  = "ap-northeast-1"
  env                     = local.env
  domain                  = "${local.env}.cloud-pratica.com"
  identifier              = "cp"
  mail_from_domain_prefix = "mail"

  // Route53 Zone
  route53_zone_id = module.route53_cloud_pratica_com.route53_zone_id

  // S3 Bucket for SES Log
  ses_log_bucket_arn = module.multiple_s3.arn_cp_ses_log_bucket

  // IAM Role for SES Configuration Set
  ses_configuration_set_role_arn = module.multiple_iam_role.role_arn_cp_ses_configuration_set

  // IAM Role for Firehose for SES Log
  ses_log_firehose_role_arn = module.multiple_iam_role.role_arn_cp_ses_log_firehose
}

module "scheduler_group_slack_metrics" {
  source = "../modules/aws/unit/scheduler_group"
  name   = "slack-metrics-${local.env}"
}
