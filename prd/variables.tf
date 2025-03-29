locals {
  env                    = "prd"
  account_id             = "850995568480"
  region                 = "ap-northeast-1"
  vpc_ip_cloud_pratica   = "10.0.0.0/16"
  base_host              = "cloud-pratica.com"
  slack_metrics_api_host = "sm-api.${local.base_host}"
  private_subnet_ids = [
    module.subnet.id_private_1a,
    module.subnet.id_private_1c,
  ]
  public_subnet_ids = [
    module.subnet.id_public_1a,
    module.subnet.id_public_1c,
  ]
  private_subnet_cidr_blocks = [
    module.subnet.cidr_block_private_1a,
    module.subnet.cidr_block_private_1c,
  ]
}
