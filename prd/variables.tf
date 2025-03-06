locals {
  env                  = "prd"
  account_id           = "850995568480"
  region               = "ap-northeast-1"
  vpc_ip_cloud_pratica = "10.0.0.0/16"
  base_host            = "cloud-pratica.com"
  kirara_host          = "kirara.${local.base_host}"
}
