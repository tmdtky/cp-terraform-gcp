terraform {
  backend "s3" {
    bucket = "cp-terraform-prd"
    key    = "main.tfstate"
    region = "ap-northeast-1"
  }
}
