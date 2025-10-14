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

module "datadog_monitor" {
  source = "../modules/aggregation/datadog/monitor"

  env          = local.env
  service_name = "cost-provider"
}
*/

# module "datadog_monitor" {
#   source = "../modules/aggregation/datadog/monitor"

#   env          = local.env
#   service_name = "cost-provider"
# }


resource "datadog_integration_aws_account" "datadog_integration" {
  account_tags   = []
  aws_account_id = "043309350350"
  aws_partition  = "aws"
  aws_regions {
    include_all = true
  }
  auth_config {
    aws_auth_config_role {
      role_name = "DatadogIntegrationRole"
    }
  }
  resources_config {
    cloud_security_posture_management_collection = true
    extended_collection                          = true
  }
  traces_config {
    xray_services {
    }
  }
  logs_config {
    lambda_forwarder {
    }
  }
  metrics_config {
    namespace_filters {
    }
  }
}
