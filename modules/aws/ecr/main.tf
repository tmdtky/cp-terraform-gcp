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
