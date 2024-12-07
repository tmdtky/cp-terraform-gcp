resource "aws_security_group" "backend" {
  name        = "cp-backend-${var.env}"
  description = "for backend"
  tags = {
    "Name" = "cp-backend-${var.env}"
  }
  ingress = [
    {
      cidr_blocks = []
      description      = ""
      from_port        = 80
      to_port          = 80
      ipv6_cidr_blocks = []
      prefix_list_ids  = []
      protocol         = "tcp"
      security_groups  = []
      self             = false
    },
  ]
  egress = local.default_egress
  vpc_id = var.vpc_id
}

resource "aws_security_group" "db" {
  name = "cp-db-${var.env}"
  tags = {
    "Name" = "cp-db-${var.env}"
  }
  ingress = [
    {
      cidr_blocks      = []
      description      = ""
      from_port        = 5432
      to_port          = 5432
      ipv6_cidr_blocks = []
      prefix_list_ids  = []
      protocol         = "tcp"
      security_groups = [
        aws_security_group.backend.id,
      ]
      self = false
    },
  ]
  egress = local.default_egress
  vpc_id = var.vpc_id
}
