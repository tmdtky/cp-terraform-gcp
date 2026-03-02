terraform {
  required_version = "~> 1.14.1" // 1.14.1 以上 1.15.0 未満 を許容

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.34.0" // 6.34.0 以上 6.35.0 未満 を許容
    }
    datadog = {
      source  = "datadog/datadog"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region  = "ap-northeast-1"
  profile = "cp-terraform-prd"

  default_tags {
    tags = {
      Env = "prd"
    }
  }
}

// prd環境ではdatadog providerのresource作成はないが、moduleでdatadog provider読み込みがある
// datadog provider初期化時に正当性を検証しないための設定をして回避する
provider "datadog" {
  validate = false
}
