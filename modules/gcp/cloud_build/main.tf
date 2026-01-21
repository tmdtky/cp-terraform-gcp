resource "google_cloudbuild_trigger" "slack_metrics" {
  project         = var.project
  location        = "asia-northeast1"
  name            = "slack-metrics-${var.env}"
  disabled        = !var.enable
  filename        = "services/slack-metrics-gcp/cloudbuild.yaml"
  included_files  = ["services/slack-metrics-gcp/**"]
  service_account = "projects/${var.project}/serviceAccounts/${var.service_account_email}"
  substitutions = {
    _PROJECT_ID = var.project
    _ENV        = var.env
  }
  approval_config {
    approval_required = false
  }
  developer_connect_event_config {
    git_repository_link = var.git_repository_link
    push {
      branch       = "^${var.trigger_branch}$"
      invert_regex = false
    }
  }
}

resource "google_cloudbuild_trigger" "db_migrator" {
  project         = var.project
  location        = "asia-northeast1"
  name            = "db-migrator-${var.env}"
  disabled        = !var.enable
  filename        = "ops/db-migrator/cloudbuild.yaml"
  included_files  = ["ops/db-migrator/**"]
  service_account = "projects/${var.project}/serviceAccounts/${var.service_account_email}"
  substitutions = {
    _PROJECT_ID = var.project
    _ENV        = var.env
  }
  approval_config {
    approval_required = false
  }
  developer_connect_event_config {
    git_repository_link = var.git_repository_link
    push {
      branch       = "^${var.trigger_branch}$"
      invert_regex = false
    }
  }
}
