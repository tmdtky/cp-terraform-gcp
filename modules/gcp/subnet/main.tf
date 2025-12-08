resource "google_compute_subnetwork" "tokyo_1" {
  project                    = var.project
  name                       = "tokyo-1-${var.env}"
  ip_cidr_range              = "10.0.0.0/24"
  network                    = var.vpc_id
  private_ip_google_access   = true
  private_ipv6_google_access = "DISABLE_GOOGLE_ACCESS"
  purpose                    = "PRIVATE"
  region                     = "asia-northeast1"
  stack_type                 = "IPV4_ONLY"
}

resource "google_compute_subnetwork" "tokyo_2" {
  project                    = var.project
  name                       = "tokyo-2-${var.env}"
  ip_cidr_range              = "10.0.1.0/24"
  network                    = var.vpc_id
  private_ip_google_access   = true
  private_ipv6_google_access = "DISABLE_GOOGLE_ACCESS"
  purpose                    = "PRIVATE"
  region                     = "asia-northeast1"
  stack_type                 = "IPV4_ONLY"
}
