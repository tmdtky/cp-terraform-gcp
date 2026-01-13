resource "google_sql_database_instance" "cloud_pratica" {
  project             = var.project
  name                = "cloud-pratica-${var.env}"
  database_version    = "POSTGRES_17"
  deletion_protection = true
  instance_type       = "CLOUD_SQL_INSTANCE"
  region              = "asia-northeast1"

  settings {
    activation_policy            = "NEVER"
    availability_type            = "ZONAL"
    connector_enforcement        = "NOT_REQUIRED"
    deletion_protection_enabled  = true
    disk_autoresize              = true
    disk_autoresize_limit        = 0
    disk_size                    = 10
    disk_type                    = "PD_SSD"
    edition                      = "ENTERPRISE"
    enable_dataplex_integration  = false
    enable_google_ml_integration = false
    pricing_plan                 = "PER_USE"
    retain_backups_on_delete     = true
    tier                         = "db-f1-micro"
    backup_configuration {
      binary_log_enabled             = false
      enabled                        = true
      location                       = "asia"
      point_in_time_recovery_enabled = true
      start_time                     = "05:00"
      transaction_log_retention_days = 7
      backup_retention_settings {
        retained_backups = 7
        retention_unit   = "COUNT"
      }
    }
    final_backup_config {
      enabled        = true
      retention_days = 30
    }
    database_flags {
      name  = "cloudsql.iam_authentication"
      value = "on"
    }
    ip_configuration {
      allocated_ip_range                            = null
      enable_private_path_for_google_cloud_services = false
      ipv4_enabled                                  = false
      private_network                               = var.vpc_id
      server_ca_mode                                = "GOOGLE_MANAGED_INTERNAL_CA"
    }
    maintenance_window {
      day          = null
      hour         = null
      update_track = "canary"
    }
    password_validation_policy {
      complexity                  = "COMPLEXITY_DEFAULT"
      disallow_username_substring = true
      enable_password_policy      = true
      min_length                  = 8
      password_change_interval    = null
      reuse_interval              = 0
    }
  }

  lifecycle {
    ignore_changes = [
      settings[0].activation_policy,
    ]
  }
}
