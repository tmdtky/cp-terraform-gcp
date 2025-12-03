terraform {
  required_version = "~> 1.11.0" // 1.11.0 以上 1.12.0 未満 を許容

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0" // 5.0 以上 6.0 未満 を許容
    }
  }
}

provider "google" {
  project                     = local.project
  impersonate_service_account = "cp-terraform-stg@cp-main-stg.iam.gserviceaccount.com"
}
