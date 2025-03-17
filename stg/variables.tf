locals {
  env                    = "stg"
  account_id             = "043309350350"
  region                 = "ap-northeast-1"
  base_host              = "stg.cloud-pratica.com"
  slack_metrics_api_host = "sm-api.${local.base_host}"
  public_subnet_ids = [
    module.subnet.id_public_1a,
    module.subnet.id_public_1c,
  ]
  private_subnet_ids = [
    module.subnet.id_private_1a,
    module.subnet.id_private_1c,
  ]
}

/************************************************************
Secret情報を以下に記載する。値は.envrcにて設定する。
************************************************************/
#variable "slack_bot_token" {}
