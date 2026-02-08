module "vpc" {
  source  = "../modules/gcp/vpc"
  project = local.project
  env     = local.env
}

module "firewall_rule" {
  source               = "../modules/gcp/firewall_rule"
  env                  = local.env
  project              = local.project
  vpc_id_cloud_pratica = module.vpc.id_cloud_pratica
  cloud_sql_ip_range   = local.cloud_sql_ip_range
  service_accounts = {
    slack_metrics_backend = module.service_account.email_slack_metrics_backend
    db_migrator           = module.service_account.email_db_migrator
    bastion               = module.service_account.email_bastion
  }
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
  slack_metrics = {
    image_tag = "dc33371"
  }
  db_migrator = {
    image_tag = "60103d3"
  }
  service_account_emails = {
    slack_metrics_backend = module.service_account.email_slack_metrics_backend
    db_migrator           = module.service_account.email_db_migrator
    cloud_tasks           = module.service_account.email_cloud_tasks
  }
}

// MEMO: コスト削減のため削除
# module "gclb" {
#   source         = "../modules/gcp/gclb"
#   env            = local.env
#   project        = local.project
#   default_domain = local.gcp_base_host
#   cloud_pratica = {
#     certificate_map_link = module.certificate_map_cp.link
#   }
# }

module "certificate_manager_gcp" {
  source  = "../modules/gcp/certificate_manager_unit"
  project = local.project
  name    = local.cm_name_for_gcp_base_host
  domain  = "*.${local.gcp_base_host}"
}

module "certificate_map_cp" {
  source  = "../modules/gcp/certificate_map_unit"
  project = local.project
  name    = "cloud-pratica-${local.env}"
  entries = [
    {
      name           = local.cm_name_for_gcp_base_host
      hostname       = "*.${local.gcp_base_host}"
      certificate_id = module.certificate_manager_gcp.id
    }
  ]
}

module "secret_manager" {
  source  = "../modules/gcp/secret_manager"
  project = local.project
  env     = local.env
}

module "cloud_dns_gcp_base_host" {
  source   = "../modules/gcp/cloud_dns_unit"
  project  = local.project
  name     = "gcp-stg-cloud-pratica-com"
  dns_name = local.gcp_base_host
  record_sets = [
    # {
    #   name   = "sm-api"
    #   type   = "A"
    #   values = [module.gclb.ip_cloud_pratica]
    # }
  ]
}

module "cloud_scheduler" {
  source  = "../modules/gcp/cloud_scheduler"
  env     = local.env
  project = local.project
  slack_metrics = {
    service_account_email = module.service_account.email_scheduler_slack_metrics
    enable                = false
  }
  cost_cutter = {
    service_account_email = module.service_account.email_scheduler_cost_cutter
    enable                = true
  }
}

module "gce" {
  source              = "../modules/gcp/gce"
  env                 = local.env
  project             = local.project
  vpc_link            = module.vpc.link_cloud_pratica
  subnet_link_tokyo_1 = module.subnet.link_tokyo_1
  bastion = {
    service_account_email = module.service_account.email_bastion
  }
}

module "gcs" {
  source  = "../modules/gcp/gcs"
  env     = local.env
  project = local.project
}

// MEMO: コスト削減のため削除
# module "cloud_armor" {
#   source  = "../modules/gcp/cloud_armor"
#   env     = local.env
#   project = local.project
#   cloud_pratica_backend = {
#     block_ip_ranges = [
#       "114.69.148.224/32" // kanai wifi
#     ]
#   }
# }

module "cloud_build" {
  source                = "../modules/gcp/cloud_build"
  env                   = local.env
  project               = local.project
  service_account_email = module.service_account.email_cloud_build
  trigger_branch        = "develop"
  enable                = false
  git_repository_link   = "projects/${local.project}/locations/asia-northeast1/connections/github-cloud-pratica/gitRepositoryLinks/cloud-pratica-cloud-pratica-backend"
}

module "cloud_tasks" {
  source  = "../modules/gcp/cloud_tasks"
  env     = local.env
  project = local.project
}
