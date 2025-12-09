resource "google_artifact_registry_repository" "cloud_pratica" {
  repository_id          = "cloud-pratica-${var.env}"
  project                = var.project
  location               = "asia-northeast1"
  cleanup_policy_dry_run = false
  format                 = "DOCKER"
  mode                   = "STANDARD_REPOSITORY"
  cleanup_policies {
    action = "KEEP"
    id     = "retain-latest-images"
    most_recent_versions {
      keep_count            = 5
      package_name_prefixes = []
    }
  }
  docker_config {
    immutable_tags = true
  }
}
