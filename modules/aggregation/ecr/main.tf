module "ecr_kirara_backend" {
  source = "../../aws/ecr"
  name   = "kirara-backend-${var.env}"
}

module "ecr_slack_command_executor" {
  source = "../../aws/ecr"
  name   = "slack-command-executor-${var.env}"
}
