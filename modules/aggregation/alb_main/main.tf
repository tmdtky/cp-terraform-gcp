
module "alb" {
  source = "../../aws/alb/alb"

  name               = "cp-alb-${var.env}"
  security_group_ids = var.security_group_ids
  subnet_ids         = var.subnet_ids
}

module "lister_https" {
  source                   = "../../aws/alb/listener/https"
  load_balancer_arn        = module.alb.arn
  certificate_arn          = var.certificate_arn
  default_target_group_arn = var.target_group_arn_slack_metrics_api
}

