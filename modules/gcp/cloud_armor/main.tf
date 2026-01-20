resource "google_compute_security_policy" "cloud_pratica_backend" {
  project = var.project
  name    = "cloud-pratica-backend-${var.env}"
  type    = "CLOUD_ARMOR"
  adaptive_protection_config {
    layer_7_ddos_defense_config {
      enable = false
    }
  }
  advanced_options_config {
    json_parsing = "STANDARD"
    log_level    = "NORMAL"
  }
  rule {
    action      = "allow"
    description = "Default rule, higher priority overrides it"
    priority    = 2147483647
    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["*"]
      }
    }
  }
  rule {
    action      = "deny(403)"
    description = "Block SQL injection"
    priority    = 1000
    match {
      versioned_expr = null
      expr {
        expression = "evaluatePreconfiguredExpr('sqli-stable')"
      }
    }
  }
  dynamic "rule" {
    for_each = length(var.cloud_pratica_backend.block_ip_ranges) > 0 ? [1] : []
    content {
      action      = "deny(403)"
      description = "Block specific IPs"
      priority    = 100
      match {
        versioned_expr = "SRC_IPS_V1"
        config {
          src_ip_ranges = var.cloud_pratica_backend.block_ip_ranges
        }
      }
    }
  }
}
