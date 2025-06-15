variable "env" {}
variable "vpc_id" {}
variable "private_subnet_cidr_blocks" {}
variable "security_group_id_cp_k8s_cluster" {
  type    = string
  default = null
}

locals {
  default_egress = [
    {
      cidr_blocks = [
        "0.0.0.0/0",
      ]
      description      = ""
      from_port        = 0
      ipv6_cidr_blocks = []
      prefix_list_ids  = []
      protocol         = "-1"
      security_groups  = []
      self             = false
      to_port          = 0
    },
  ]
}
