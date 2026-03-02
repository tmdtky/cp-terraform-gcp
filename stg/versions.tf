terraform {
  required_version = "~> 1.14.1" // 1.14.1 以上 1.15.0 未満 を許容

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.34.0" // 6.34.0 以上 6.35.0 未満 を許容
    }
    datadog = {
      source = "DataDog/datadog"
    }
  }
}

provider "aws" {
  region  = "ap-northeast-1"
  profile = "cp-terraform-stg"

  default_tags {
    tags = {
      Env = "stg"
    }
  }
}

provider "datadog" {
  api_key = local.datadog_keys.api_key
  app_key = local.datadog_keys.app_key
  api_url = "https://ap1.datadoghq.com"
}
