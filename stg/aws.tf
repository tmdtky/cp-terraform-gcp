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

module "internet_gateway" {
  source = "../modules/aws/internet_gateway"
  name   = "cp-igw-${local.env}"
  vpc_id = module.vpc.id
}

module "nat_1a" {
  source    = "../modules/aws/nat"
  name      = "cp-nat-1a-${local.env}"
  subnet_id = module.vpc.subnet[local.subnets.public_1a].id
}

module "route_table_private" {
  source = "../modules/aws/route_table"
  name   = "cp-rtb-private-${local.env}"
  vpc_id = module.vpc.id
  subnet_ids = [
    module.vpc.subnet[local.subnets.private_1a].id,
    module.vpc.subnet[local.subnets.private_1c].id,
  ]
  routes = [
    {
      cidr_block     = "0.0.0.0/0"
      nat_gateway_id = module.nat_1a.id
    },
  ]
}

module "route_table_public" {
  source = "../modules/aws/route_table"
  name   = "cp-rtb-public-${local.env}"
  vpc_id = module.vpc.id
  subnet_ids = [
    module.vpc.subnet[local.subnets.public_1a].id,
    module.vpc.subnet[local.subnets.public_1c].id,
  ]
  routes = [
    {
      cidr_block          = "0.0.0.0/0"
      internet_gateway_id = module.internet_gateway.id
    },
  ]
}

module "aggregation_security_group" {
  source = "../modules/aws/aggregation/security_group"
  env    = local.env
  vpc_id = module.vpc.id
}

module "aggregation_s3" {
  source = "../modules/aws/aggregation/s3"
  env    = local.env
}

module "aggregation_iam_role" {
  source = "../modules/aws/aggregation/iam_role"
  env    = local.env
}

module "ec2_bastion" {
  source               = "../modules/aws/ec2"
  name                 = "cp-bastion-${local.env}"
  subnet_id            = module.vpc.subnet[local.subnets.private_1a].id
  iam_instance_profile = module.aggregation_iam_role.instance_profile_cp_bastion
  security_group_ids = [
    module.aggregation_security_group.id_bastion,
  ]
}

module "aggregation_ecr" {
  source = "../modules/aws/aggregation/ecr"
  env    = local.env
}

# TODO: ACMの設定を行う
# module "acm_cloud_pratica_com_ap_northeast_1" {
#   source = "../modules/aws/acm"
#   domain_name = "*.stg.cloud-pratica.com"
#   providers = {
#     aws = aws
#   }
# }

# module "acm_cloud_pratica_com_us_east_1" {
#   source = "../modules/aws/acm"
#   domain_name = "*.stg.cloud-pratica.com"
#   providers = {
#     aws = aws.us-east-1
#   }
# }

