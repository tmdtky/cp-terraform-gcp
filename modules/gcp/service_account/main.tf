module "slack_metrics" {
  source     = "../service_account_unit"
  project    = var.project
  account_id = "slack-metrics-${var.env}"
  roles = [
    "roles/secretmanager.secretAccessor",
  ]
}
