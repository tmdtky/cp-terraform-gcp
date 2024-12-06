terraform {
  backend "s3" {
    bucket = "cloud-pratica-terraform-stg"
    key    = "main.tfstate"
    region = "ap-northeast-1"
  }
}
