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

# module "nat_1a" {
#   source    = "../modules/aws/nat"
#   name      = "cp-nat-1a-${local.env}"
#   subnet_id = module.vpc.subnet[local.subnets.public_1a].id
# }

# module "route_table_private" {
#   source = "../modules/aws/route_table"
#   name   = "cp-route-table-private-${local.env}"
#   vpc_id = module.vpc.id
#   subnet_ids = [
#     local.subnets.private_1a,
#     local.subnets.private_1c,
#   ]
#   routes = [
#     {
#       cidr_block     = "0.0.0.0/0"
#       nat_gateway_id = module.nat_1a.id
#     },
#   ]
# }