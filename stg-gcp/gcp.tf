module "vpc" {
  source  = "../modules/gcp/vpc"
  project = local.project
  env     = local.env
}

module "subnet" {
  source  = "../modules/gcp/subnet"
  project = local.project
  env     = local.env
  vpc_id  = module.vpc.id_cloud_pratica
}

module "artifact_registry" {
  source  = "../modules/gcp/artifact_registry"
  env     = local.env
  project = local.project
}

module "service_account" {
  source  = "../modules/gcp/service_account"
  env     = local.env
  project = local.project
}

module "cloud_sql" {
  source  = "../modules/gcp/cloud_sql"
  env     = local.env
  project = local.project
  vpc_id  = module.vpc.id_cloud_pratica
}

module "cloud_run" {
  source  = "../modules/gcp/cloud_run"
  env     = local.env
  project = local.project
  slack_metrics_api = {
    image_uri = "asia-northeast1-docker.pkg.dev/cp-main-stg/cloud-pratica-stg/slack-metrics@sha256:0026d14eba4acf1c700748e73152d763a82afece81151a267817d75974fbd7d4"
  }
}

module "gclb" {
  source         = "../modules/gcp/gclb"
  env            = local.env
  project        = local.project
  default_domain = "gcp-stg.cloud-pratica.com"
}

module "certificate_manager_gcp" {
  source  = "../modules/gcp/certificate_manager_unit"
  project = local.project
  name    = "gcp-stg-cloud-pratica-com-global"
  domain  = "*.gcp-stg.cloud-pratica.com"
}

# import {
#   to = google_cloud_run_service.tmp
#   id = "locations/asia-northeast1/namespaces/cp-main-stg/services/slack-metrics-api-stg"
# }

# import {
#   to = google_compute_global_forwarding_rule.tmp
#   id = "projects/cp-main-stg/global/forwardingRules/cloud-pratica-stg-forwarding-rule"
# }

# import {
#   to = google_compute_target_https_proxy.cp_https
#   id = "projects/cp-main-stg/global/targetHttpsProxies/cloud-pratica-stg-target-proxy-2"
# }

# import {
#   to = google_compute_url_map.tmp
#   id = "projects/cp-main-stg/global/urlMaps/cloud-pratica-stg"
# }

# import {
#   to = google_compute_backend_service.tmp
#   id = "projects/cp-main-stg/global/backendServices/slack-metrics-api"
# }

# import {
#   to = google_compute_region_network_endpoint_group.tmp
#   id = "projects/cp-main-stg/regions/asia-northeast1/networkEndpointGroups/slack-metrics-api-stg"
# }

# import {
#   to = google_compute_managed_ssl_certificate.tmp
#   id = "projects/cp-main-stg/global/sslCertificates/default"
# }

# import {
#   to = google_certificate_manager_certificate.default
#   id = "projects/cp-main-stg/locations/global/certificates/gcp-stg-cloud-pratica-com-global"
# }
