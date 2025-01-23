module "slack_metrics_api" {
  source = "../../aws/target_group/http"

  vpc_id = var.vpc_id
  name   = "slack-metrics-api-${var.env}"
  health_check = {
    path    = "/api/health"
    matcher = "200"
  }
}
