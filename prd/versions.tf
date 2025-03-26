terraform {
  required_version = ">= 1.9.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.83.0"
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

provider "aws" {
  region  = "us-east-1"
  profile = "cp-terraform-prd"
  alias   = "us_east_1"

  default_tags {
    tags = {
      Env = "prd"
    }
  }
}
