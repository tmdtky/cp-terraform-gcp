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

module "multiple_s3" {
  source = "../modules/aws/multiple/s3"
  env    = local.env
}

module "multiple_iam_role" {
  source     = "../modules/aws/multiple/iam_role"
  env        = local.env
  region     = local.region
  account_id = local.account_id
  // ReadOnlyAccessロールにアクセスできるアカウントID
  allowed_read_only_account_ids = []
  // PowerUserAccessロールにアクセスできるアカウントID
  allowed_power_user_account_ids = []
  // AdministratorAccessロールにアクセスできるアカウントID
  allowed_administrator_account_ids = [
    "225989359336", // ぐらめる
  ]
  // SES Configuration Set
  cp_ses_configuration_set_arn = module.ses_cp.arn_ses_configuration_set
}

module "route53_cloud_pratica_com" {
  source = "../modules/aws/unit/route53"
  domain = "cloud-pratica.com"
}

module "ses_cp" {
  source                  = "../modules/aws/custom/ses"
  region                  = "ap-northeast-1"
  env                     = local.env
  domain                  = "cloud-pratica.com"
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
