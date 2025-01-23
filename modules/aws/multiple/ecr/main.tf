module "ecr_kirara_backend" {
  source = "../../unit/ecr"
  name   = "kirara-backend-${var.env}"
}

module "ecr_slack_command_executor" {
  source = "../../unit/ecr"
  name   = "slack-command-executor-${var.env}"
}

module "ecr_db_migrator" {
  source = "../../unit/ecr"
  name   = "db-migrator-${var.env}"
}

module "ecr_slack_metrics" {
  source = "../../unit/ecr"
  name   = "slack-metrics-${var.env}"
}
