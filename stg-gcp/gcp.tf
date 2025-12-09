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

# import {
#   to = google_sql_database_instance.tmp
#   id = "projects/cp-main-stg/instances/cloud-pratica-stg"
# }
