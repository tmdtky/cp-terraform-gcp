module "ecr_slack_command_executor" {
  source = "../ecr_unit"
  name   = "slack-command-executor-${var.env}"
}

module "ecr_db_migrator" {
  source = "../ecr_unit"
  name   = "db-migrator-${var.env}"
}

module "ecr_slack_metrics" {
  source = "../ecr_unit"
  name   = "slack-metrics-${var.env}"
}

// MEMO: AWS 応用コースのStep Functionsチャプターで使用
module "ecr_practice_lambda_calculate" {
  source = "../ecr_unit"
  name   = "practice-lambda-calculate-${var.env}"
}

// MEMO: AWS 応用コースのStep Functionsチャプターで使用
module "ecr_practice_ecs_calculate" {
  source = "../ecr_unit"
  name   = "practice-ecs-calculate-${var.env}"
}

module "media_compressor_invoker" {
  source = "../ecr_unit"
  name   = "media-compressor-invoker-${var.env}"
}

module "media_compressor_compress_image" {
  source = "../ecr_unit"
  name   = "media-compressor-compress-image-${var.env}"
}

module "media_compressor_compress_video" {
  source = "../ecr_unit"
  name   = "media-compressor-compress-video-${var.env}"
}

module "media_compressor_notify_result" {
  source = "../ecr_unit"
  name   = "media-compressor-notify-result-${var.env}"
}

module "slack_metrics_lambda" {
  source = "../ecr_unit"
  name   = "slack-metrics-lambda-${var.env}"
}

// MEMO: AWS 道場コースの監査ログ基盤で使用
module "firehose_cwlogs_transformer" {
  source = "../ecr_unit"
  name   = "firehose-cwlogs-transformer-${var.env}"
}

// MEMO: Datadogコースで使用
module "ecr_cost_aggregator" {
  source = "../ecr_unit"
  name   = "cost-aggregator-${var.env}"
}

module "ecr_cost_provider" {
  source = "../ecr_unit"
  name   = "cost-provider-${var.env}"
}

module "ecr_slack_metrics_datadog" {
  source               = "../ecr_unit"
  name                 = "slack-metrics-datadog-${var.env}"
  image_tag_mutability = "MUTABLE" // MEMO: Debugしやすいようにするため
}
