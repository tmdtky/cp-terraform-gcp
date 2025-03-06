locals {
  env                    = "stg"
  account_id             = "043309350350"
  region                 = "ap-northeast-1"
  vpc_ip_cloud_pratica   = "10.0.0.0/16"
  base_host              = "stg.cloud-pratica.com"
  kirara_host            = "kirara.${local.base_host}"
  slack_metrics_api_host = "sm-api.${local.base_host}"
  public_subnet_ids = [
    module.subnet.id_public_1a,
    module.subnet.id_public_1c,
  ]
  private_subnet_ids = [
    module.subnet.id_private_1a,
    module.subnet.id_private_1c,
  ]
  ecs_task_definition_arns = {
    slack_metrics_batch = "arn:aws:ecs:${local.region}:${local.account_id}:task-definition/slack-metrics-batch-${local.env}"
  }
}

/************************************************************
Secret情報を以下に記載する。値は.envrcにて設定する。
************************************************************/
#variable "slack_bot_token" {}
