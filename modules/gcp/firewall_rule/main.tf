resource "google_compute_firewall" "allow_postgres_from_slack_metrics_backend" {
  project            = var.project
  network            = var.vpc_id_cloud_pratica
  name               = "allow-postgres-from-slack-metrics-backend-${var.env}"
  direction          = "EGRESS"
  destination_ranges = [var.cloud_sql_ip_range]
  priority           = 1000
  allow {
    ports    = ["5432"]
    protocol = "tcp"
  }
  target_service_accounts = [
    var.service_accounts.slack_metrics_backend,
  ]
}

resource "google_compute_firewall" "allow_postgres_from_db_migrator" {
  project            = var.project
  network            = var.vpc_id_cloud_pratica
  name               = "allow-postgres-from-db-migrator-${var.env}"
  direction          = "EGRESS"
  destination_ranges = [var.cloud_sql_ip_range]
  priority           = 1000
  allow {
    ports    = ["5432"]
    protocol = "tcp"
  }
  target_service_accounts = [
    var.service_accounts.db_migrator,
  ]
}

resource "google_compute_firewall" "deny_postgres_from_any" {
  project            = var.project
  network            = var.vpc_id_cloud_pratica
  name               = "deny-postgres-from-any-${var.env}"
  direction          = "EGRESS"
  destination_ranges = [var.cloud_sql_ip_range]
  priority           = 10000
  deny {
    ports    = ["5432"]
    protocol = "tcp"
  }
}

resource "google_compute_firewall" "allow_ssh_from_iap_to_bastion" {
  project       = var.project
  network       = var.vpc_id_cloud_pratica
  name          = "allow-ssh-from-iap-to-bastion-${var.env}"
  direction     = "INGRESS"
  source_ranges = ["35.235.240.0/20"]
  priority      = 2000
  allow {
    ports    = ["22", "5432"]
    protocol = "tcp"
  }
  target_service_accounts = [
    var.service_accounts.bastion,
  ]
}
