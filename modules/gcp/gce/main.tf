resource "google_compute_instance" "bastion" {
  project                    = var.project
  name                       = "bastion-${var.env}"
  zone                       = "asia-northeast1-a"
  key_revocation_action_type = "NONE"
  machine_type               = var.bastion.machine_type
  metadata = {
    startup-script = <<-SCRIPT
      cloud-sql-proxy --private-ip --address=0.0.0.0 --port=5432 ${local.cloud_sql_connection_string}
    SCRIPT
  }
  boot_disk {
    auto_delete = true
    initialize_params {
      type         = "pd-standard"
      architecture = "X86_64"
      image        = var.bastion.image
      size         = 10
    }
  }
  network_interface {
    network            = var.vpc_link
    subnetwork         = var.subnet_link_tokyo_1
    subnetwork_project = var.project
  }
  scheduling {
    preemptible                 = true
    provisioning_model          = "SPOT"
    instance_termination_action = "STOP"
    automatic_restart           = false
  }
  service_account {
    email  = var.bastion.service_account_email
    scopes = [local.oauth_token_scope]
  }
  shielded_instance_config {
    enable_integrity_monitoring = true
    enable_secure_boot          = false
    enable_vtpm                 = true
  }
}
