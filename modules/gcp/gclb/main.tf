resource "google_compute_global_forwarding_rule" "cp_https" {
  project               = var.project
  name                  = "cp-https-${var.env}"
  ip_protocol           = "TCP"
  ip_version            = "IPV4"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  port_range            = "443-443"
  source_ip_ranges      = []
  target                = google_compute_target_https_proxy.cp_https.self_link
}

resource "google_compute_target_https_proxy" "cp_https" {
  project = var.project
  // MEMO: 自動生成される名前は変更できない
  name             = "cloud-pratica-${var.env}-target-proxy"
  certificate_map  = var.cloud_pratica.certificate_map_link
  ssl_certificates = [google_compute_managed_ssl_certificate.default.self_link]
  url_map          = google_compute_url_map.cloud_pratica.self_link
}

resource "google_compute_url_map" "cloud_pratica" {
  project         = var.project
  name            = "cloud-pratica-${var.env}"
  default_service = google_compute_backend_service.slack_metrics_api.self_link
}

resource "google_compute_backend_service" "slack_metrics_api" {
  project                         = var.project
  name                            = "slack-metrics-api-${var.env}"
  enable_cdn                      = false
  load_balancing_scheme           = "EXTERNAL_MANAGED"
  locality_lb_policy              = "ROUND_ROBIN"
  timeout_sec                     = 30
  connection_draining_timeout_sec = 0
  backend {
    balancing_mode               = "UTILIZATION"
    capacity_scaler              = 1
    group                        = google_compute_region_network_endpoint_group.slack_metrics_api.self_link
    max_connections              = 0
    max_connections_per_endpoint = 0
    max_connections_per_instance = 0
    max_rate                     = 0
    max_rate_per_endpoint        = 0
    max_rate_per_instance        = 0
    max_utilization              = 0
  }
  log_config {
    enable      = false
    sample_rate = 0
  }
}

resource "google_compute_region_network_endpoint_group" "slack_metrics_api" {
  project               = var.project
  name                  = "slack-metrics-api-${var.env}"
  network_endpoint_type = "SERVERLESS"
  region                = "https://www.googleapis.com/compute/v1/projects/${var.project}/regions/asia-northeast1"
  cloud_run {
    service = "slack-metrics-api-${var.env}"
  }
}

resource "google_compute_managed_ssl_certificate" "default" {
  name    = "default"
  project = var.project
  type    = "MANAGED"
  managed {
    domains = [var.default_domain]
  }
}
