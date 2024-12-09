terraform {
  required_version = ">= 1.9.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.72.1"
    }
  }
}

provider "aws" {
  region  = "ap-northeast-1"
  profile = "cloud-pratica-terraform-stg"

  default_tags {
    tags = {
      Env = "stg"
    }
  }
}

provider "aws" {
  region  = "us-east-1"
  profile = "cloud-pratica-terraform-stg"
  alias   = "us-east-1"

  default_tags {
    tags = {
      Env = "stg"
    }
  }
}
