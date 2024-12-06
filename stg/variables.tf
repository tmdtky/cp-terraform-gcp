locals {
  env                  = "stg"
  account_id           = "047719614030"
  vpc_ip_cloud_pratica = "10.0.0.0/16"
  subnets = {
    public_1a  = "public-subnet-1a-${local.env}"
    public_1c  = "public-subnet-1c-${local.env}"
    private_1a = "private-subnet-1a-${local.env}"
    private_1c = "private-subnet-1c-${local.env}"
  }
}
