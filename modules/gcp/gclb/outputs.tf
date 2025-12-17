output "ip_cloud_pratica" {
  value = google_compute_global_forwarding_rule.cp_https.ip_address
}
