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

# import {
#   to = google_compute_subnetwork.tmp
#   id = "projects/cp-main-stg/regions/asia-northeast1/subnetworks/tokyo-1-stg"
# }
