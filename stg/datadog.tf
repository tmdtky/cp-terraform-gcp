/*
module "datadog_aws" {
  source = "../modules/aggregation/datadog/aws"

  env           = local.env
  dd_api_key    = local.datadog_key.api_key
  dd_app_key    = local.datadog_key.app_key
  dd_site       = local.datadog_site
  subnet_ids    = local.private_subnet_ids
  account_id    = local.account_id
  region        = local.region
  base_host     = local.base_host
  cost_api_host = "cost-api.${local.base_host}"
  services      = local.services
}
*/

resource "datadog_service_level_objective" "service_level_objective" {
  description = null
  name        = "[cost-provider] [stg] gRPC availability"
  tags = [
    "service:cost-provider",
  ]
  target_threshold = 99.5
  timeframe        = "30d"
  type             = "metric"

  query {
    denominator = "sum:trace.grpc.server.hits{service:cost-provider, env:stg}.as_count()"
    numerator   = "sum:trace.grpc.server.hits{service:cost-provider, env:stg}.as_count() - sum:trace.grpc.server.errors{service:cost-provider, env:stg}.as_count()"
  }

  thresholds {
    target          = 99.5
    timeframe       = "30d"
    warning         = 0
    warning_display = null
  }
}

resource "datadog_monitor" "slo_monitor_short_burn_rate" {
  message             = "A lot of error budget has been consumed."
  name                = "[cost-provider][stg] gRPC availability Short Burn Rate"
  query               = "burn_rate(\"a82d9976e12d5c5797048b8834aed087\").over(\"30d\").long_window(\"1h\").short_window(\"5m\") > 14.4"
  require_full_window = false
  type                = "slo alert"
  monitor_thresholds {
    critical = "14.4"
  }
}

resource "datadog_monitor" "slo_monitor_medium_burn_rate" {
  message             = "A lot of error budget has been consumed."
  name                = "[cost-provider][stg] gRPC availability Medium Burn Rate"
  query               = "burn_rate(\"a82d9976e12d5c5797048b8834aed087\").over(\"30d\").long_window(\"6h\").short_window(\"30m\") > 6"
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
  name                = "[cost-provider][stg] gRPC availability SLO Burn Rate"
  query               = "9834775 || 9834891"
  require_full_window = false
  type                = "composite"
}
