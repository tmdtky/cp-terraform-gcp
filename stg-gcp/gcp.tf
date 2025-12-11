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
