locals {
  env                  = "stg"
  account_id           = "043309350350"
  region               = "ap-northeast-1"
  vpc_ip_cloud_pratica = "10.0.0.0/16"
  subnets = {
    public_1a  = "public-subnet-1a-${local.env}"
    public_1c  = "public-subnet-1c-${local.env}"
    private_1a = "private-subnet-1a-${local.env}"
    private_1c = "private-subnet-1c-${local.env}"
  }
  base_host              = "stg.cloud-pratica.com"
  kirara_host            = "kirara.${local.base_host}"
  slack_metrics_api_host = "sm-api.${local.base_host}"
  private_subnet_ids = [
    module.vpc.subnet[local.subnets.private_1a].id,
    module.vpc.subnet[local.subnets.private_1c].id,
  ]
  ecs_task_definition_arns = {
    slack_metrics_batch = "arn:aws:ecs:${local.region}:${local.account_id}:task-definition/slack-metrics-batch-${local.env}"
  }
}

/************************************************************
Secret情報を以下に記載する。値は.envrcにて設定する。
************************************************************/
#variable "slack_bot_token" {}
