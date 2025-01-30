module "multiple_iam_role" {
  source = "../modules/aws/multiple/iam_role"
  env    = local.env
  region = local.region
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
  ses_configuration_set_arn = ""
}
