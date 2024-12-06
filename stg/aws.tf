module "vpc" {
  source         = "../modules/aws/vpc"
  vpc_name       = "cloud-pratica-${local.env}"
  vpc_cidr_block = local.vpc_ip_cloud_pratica
  subnets = [
    {
      name       = local.subnets.public_1a
      cidr_block = "10.0.0.0/18"
      az         = "ap-northeast-1a"
      is_public  = true
    },
    {
      name       = local.subnets.public_1c
      cidr_block = "10.0.64.0/18"
      az         = "ap-northeast-1c"
      is_public  = true
    },
    {
      name       = local.subnets.private_1a
      cidr_block = "10.0.128.0/18"
      az         = "ap-northeast-1a"
      is_public  = false
    },
    {
      name       = local.subnets.private_1c
      cidr_block = "10.0.192.0/18"
      az         = "ap-northeast-1c"
      is_public  = false
    },
  ]
}
