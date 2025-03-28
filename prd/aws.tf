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
}

module "s3" {
  source = "../modules/aws/s3"
  env    = local.env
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
  allowed_read_only_account_ids = []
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
    domain = "cloud-pratica.com"
  }
}

module "secrets_manager" {
  source = "../modules/aws/secrets_manager"
  env    = local.env
}

module "acm_cloud_pratica_com_ap_northeast_1" {
  source      = "../modules/aws/acm_unit"
  domain_name = "*.cloud-pratica.com"
  providers = {
    aws = aws
  }
}

module "acm_cloud_pratica_com_us_east_1" {
  source      = "../modules/aws/acm_unit"
  domain_name = "*.cloud-pratica.com"
  providers = {
    aws = aws.us_east_1
  }
}

module "ecs" {
  source = "../modules/aws/ecs"
  env    = local.env
  // cloud-pratica-backendクラスター
  slack_metrics_api = {
    name                   = "slack-metrics-api-${local.env}"
    task_definition        = ""
    enable_execute_command = true
    capacity_provider      = "FARGATE_SPOT"
    target_group_arn       = ""
    security_group_ids     = [module.security_group.id_slack_metrics_backend]
    subnet_ids             = local.private_subnet_ids
  }
}

module "ec2" {
  env              = local.env
  source           = "../modules/aws/ec2"
  public_subnet_id = module.subnet.id_public_1a
  bastion = {
    ami_id               = "ami-052954b0d577f665a" // stg環境で構築した踏み台サーバのAMI ID
    iam_instance_profile = module.iam_role.instance_profile_cp_bastion
    security_group_id    = module.security_group.id_bastion
  }
  nat_1a = {
    ami_id               = "ami-0a50dfac35bfffc3c" // stg環境で構築したNATインスタンスのAMI ID
    iam_instance_profile = module.iam_role.instance_profile_cp_nat
    security_group_id    = module.security_group.id_nat
  }
}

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
