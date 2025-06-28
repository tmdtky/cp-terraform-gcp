locals {
  env                    = "stg"
  account_id             = "043309350350"
  region                 = "ap-northeast-1"
  base_host              = "stg.cloud-pratica.com"
  slack_metrics_host     = "sm.${local.base_host}"
  slack_metrics_api_host = "sm-api.${local.base_host}"
  static_kirara_host     = "static-kirara.${local.base_host}"
  public_subnet_ids = [
    module.subnet.id_public_1a,
    module.subnet.id_public_1c,
  ]
  private_subnet_ids = [
    module.subnet.id_private_1a,
    module.subnet.id_private_1c,
  ]
  private_subnet_cidr_blocks = [
    module.subnet.cidr_block_private_1a,
    module.subnet.cidr_block_private_1c,
  ]
  // MEMO: Amplifyはコンソール管理の方が生産性が高いため、ローカル変数で参照する
  amplify_domain_name_slack_metrics = "develop.dwgwmqyenb7d6.amplifyapp.com"
  // retrieve from secret manager
  datadog_key = jsondecode(
    data.aws_secretsmanager_secret_version.datadog_key.secret_string
  )
  datadog_site               = "ap1.datadoghq.com"
  enable_datadog_integration = true
}

data "aws_secretsmanager_secret_version" "datadog_key" {
  secret_id = "datadog-stg"
}

/************************************************************
Secret情報を以下に記載する。値は.envrcにて設定する。
************************************************************/
#variable "slack_bot_token" {}
