module "ecr_kirara_backend" {
  source = "../ecr_unit"
  name   = "kirara-backend-${var.env}"
}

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
