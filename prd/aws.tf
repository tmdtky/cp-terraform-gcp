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

module "s3" {
  source = "../modules/aws/s3"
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
  allowed_power_user_account_ids = []
  // AdministratorAccessロールにアクセスできるアカウントID
  allowed_administrator_account_ids = [
    "225989359336", // ぐらめる
  ]
  // Github Actions OIDC Provider
  oidc_github_actions_arn = module.oidc_github_actions.github_actions_arn
}

module "route53_cloud_pratica_com" {
  source    = "../modules/aws/route53"
  zone_name = local.base_host
  records   = []
}

module "ses_cp" {
  source                  = "../modules/aws/ses"
  env                     = local.env
  domain                  = "cloud-pratica.com"
  identifier              = "cp"
  mail_from_domain_prefix = "mail"
}
