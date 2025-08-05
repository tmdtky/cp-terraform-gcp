resource "aws_wafv2_web_acl" "cloud_pratica_tokyo" {
  description   = null
  name          = "cloud-pratica-tokyo-${var.env}"
  name_prefix   = null
  region        = "ap-northeast-1"
  rule_json     = null
  scope         = "REGIONAL"
  tags          = {}
  tags_all      = {}
  token_domains = []
  default_action {
    allow {}
  }
  dynamic "rule" {
    for_each = var.system_maintenance.enabled ? [1] : []
    content {
      name     = "system-maintenance-${var.env}"
      priority = 0
      override_action {
        none {
        }
      }
      statement {
        rule_group_reference_statement {
          arn = aws_wafv2_rule_group.system_maintenance.arn
        }
      }
      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "system-maintenance-${var.env}"
        sampled_requests_enabled   = true
      }
    }
  }
  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "cloud-pratica-tokyo-${var.env}"
    sampled_requests_enabled   = true
  }
}

resource "aws_wafv2_rule_group" "system_maintenance" {
  capacity = 1
  name     = "system-maintenance-${var.env}"
  region   = "ap-northeast-1"
  scope    = "REGIONAL"
  custom_response_body {
    content = templatefile("${path.module}/file/system_maintenance.html", {
      var = {
        end_time = var.system_maintenance.end_time
      }
    })
    content_type = "TEXT_HTML"
    key          = "system-maintenance"
  }
  rule {
    name     = "system-maintenance-${var.env}"
    priority = 0
    action {
      block {
        custom_response {
          custom_response_body_key = "system-maintenance"
          response_code            = 503
        }
      }
    }
    statement {
      not_statement {
        statement {
          ip_set_reference_statement {
            arn = aws_wafv2_ip_set.home.arn
          }
        }
      }
    }
    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "system-maintenance-${var.env}"
      sampled_requests_enabled   = true
    }
  }
  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "system-maintenance-${var.env}"
    sampled_requests_enabled   = true
  }
}

resource "aws_wafv2_ip_set" "home" {
  name               = "home"
  region             = "ap-northeast-1"
  scope              = "REGIONAL"
  ip_address_version = "IPV4"
  addresses          = var.system_maintenance.ip_sets
}
