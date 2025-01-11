module "ecr_kirara_backend" {
  source = "../../ecr"
  name   = "kirara-backend-${var.env}"
}

module "ecr_slack_command_executor" {
  source = "../../ecr"
  name   = "slack-command-executor-${var.env}"
}
