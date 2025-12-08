resource "google_compute_network" "cloud_pratica" {
  project                                   = var.project
  name                                      = "cloud-pratica-${var.env}"
  auto_create_subnetworks                   = false
  delete_default_routes_on_create           = false
  enable_ula_internal_ipv6                  = false
  network_firewall_policy_enforcement_order = "AFTER_CLASSIC_FIREWALL"
  routing_mode                              = "REGIONAL"
}
