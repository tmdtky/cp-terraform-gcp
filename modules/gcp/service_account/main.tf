module "slack_metrics_backend" {
  source     = "../service_account_unit"
  project    = var.project
  account_id = "slack-metrics-backend-${var.env}"
  roles = [
    "roles/secretmanager.secretAccessor",
    "roles/cloudtasks.enqueuer",
    "roles/iam.serviceAccountUser"
  ]
}

module "db_migrator" {
  source     = "../service_account_unit"
  project    = var.project
  account_id = "db-migrator-${var.env}"
  roles = [
    "roles/secretmanager.secretAccessor",
  ]
}

module "scheduler_slack_metrics" {
  source     = "../service_account_unit"
  project    = var.project
  account_id = "scheduler-slack-metrics-${var.env}"
  roles = [
    "roles/run.developer",
  ]
}

module "scheduler_cost_cutter" {
  source     = "../service_account_unit"
  project    = var.project
  account_id = "scheduler-cost-cutter-${var.env}"
  roles = [
    "roles/cloudsql.editor",
    "roles/compute.instanceAdmin.v1",
  ]
}

module "cloud_tasks" {
  source     = "../service_account_unit"
  project    = var.project
  account_id = "cloud-tasks-${var.env}"
  roles = [
    "roles/run.invoker",
  ]
}

module "bastion" {
  source     = "../service_account_unit"
  project    = var.project
  account_id = "bastion-${var.env}"
  roles = [
    "roles/cloudsql.client",
  ]
}

module "cloud_build" {
  source     = "../service_account_unit"
  project    = var.project
  account_id = "cloud-build-${var.env}"
  roles = [
    "roles/run.developer",
    "roles/artifactregistry.writer",
    "roles/developerconnect.readTokenAccessor",
    "roles/logging.logWriter",
    "roles/iam.serviceAccountUser"
  ]
}
