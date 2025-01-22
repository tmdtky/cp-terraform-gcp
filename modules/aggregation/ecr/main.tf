module "ecr_kirara_backend" {
  source = "../../aws/ecr"
  name   = "kirara-backend-${var.env}"
}

module "ecr_slack_command_executor" {
  source = "../../aws/ecr"
  name   = "slack-command-executor-${var.env}"
}

module "ecr_db_migrator" {
  source = "../../aws/ecr"
  name   = "db-migrator-${var.env}"
}

module "ecr_slack_metrics" {
  source = "../../aws/ecr"
  name   = "slack-metrics-${var.env}"
}
