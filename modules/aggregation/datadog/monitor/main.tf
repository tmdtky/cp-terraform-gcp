resource "datadog_service_level_objective" "service_level_objective" {
  name = "[${var.service_name}] [${var.env}] gRPC availability"
  tags = [
    "service:${var.service_name}",
  ]
  target_threshold = 99.5
  timeframe        = "30d"
  type             = "metric"

  query {
    denominator = "sum:trace.grpc.server.hits{service:cost-provider, env:stg}.as_count()"
    numerator   = "sum:trace.grpc.server.hits{service:cost-provider, env:stg}.as_count() - sum:trace.grpc.server.errors{service:cost-provider, env:stg}.as_count()"
  }

  thresholds {
    target    = 99.5
    timeframe = "30d"
  }
}

resource "datadog_monitor" "slo_monitor_short_burn_rate" {
  message             = "A lot of error budget has been consumed."
  name                = "[${var.service_name}][${var.env}] gRPC availability Short Burn Rate"
  query               = "burn_rate(\"${datadog_service_level_objective.service_level_objective.id}\").over(\"30d\").long_window(\"1h\").short_window(\"5m\") > 14.4"
  require_full_window = false
  type                = "slo alert"
  monitor_thresholds {
    critical = "14.4"
  }
}

resource "datadog_monitor" "slo_monitor_medium_burn_rate" {
  message             = "A lot of error budget has been consumed."
  name                = "[${var.service_name}][${var.env}] gRPC availability Medium Burn Rate"
  query               = "burn_rate(\"${datadog_service_level_objective.service_level_objective.id}\").over(\"30d\").long_window(\"6h\").short_window(\"30m\") > 6"
  require_full_window = false
  type                = "slo alert"
  monitor_thresholds {
    critical = "6"
  }
}

resource "datadog_monitor" "slo_monitor" {
  include_tags        = false
  message             = <<-EOT
        A lot of error budget has been consumed.

        Short burn rate: {{a.value}} (threshold: 14.4)
        Medium burn rate: {{b.value}} (threshold: 6)

        @slack-ntf-datadog-alert
    EOT
  name                = "[${var.service_name}][${var.env}] gRPC availability SLO Burn Rate"
  query               = "${datadog_monitor.slo_monitor_short_burn_rate.id} || ${datadog_monitor.slo_monitor_medium_burn_rate.id}"
  require_full_window = false
  type                = "composite"
}
