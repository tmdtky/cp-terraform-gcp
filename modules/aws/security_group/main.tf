resource "aws_security_group" "alb_cp" {
  name = "cp-alb-${var.env}"
  tags = {
    "Name" = "cp-alb-${var.env}"
  }
  ingress = [
    {
      description = ""
      cidr_blocks = [
        "0.0.0.0/0",
      ]
      from_port        = 443
      ipv6_cidr_blocks = []
      prefix_list_ids  = []
      protocol         = "tcp"
      security_groups  = []
      self             = false
      to_port          = 443
    },
  ]
  egress = local.default_egress
  vpc_id = var.vpc_id
}

resource "aws_security_group" "slack_metrics_backend" {
  name = "cp-slack-metrics-backend-${var.env}"
  tags = {
    "Name" = "cp-slack-metrics-backend-${var.env}"
  }
  ingress = [
    {
      description      = ""
      cidr_blocks      = []
      from_port        = 8080
      to_port          = 8080
      ipv6_cidr_blocks = []
      prefix_list_ids  = []
      protocol         = "tcp"
      security_groups = [
        aws_security_group.alb_cp.id,
      ]
      self = false
    },
  ]
  egress = local.default_egress
  vpc_id = var.vpc_id
}

resource "aws_security_group" "db_migrator" {
  name = "cp-db-migrator-${var.env}"
  tags = {
    "Name" = "cp-db-migrator-${var.env}"
  }
  ingress = []
  egress  = local.default_egress
  vpc_id  = var.vpc_id
}

resource "aws_security_group" "db" {
  name = "cp-db-${var.env}"
  tags = {
    "Name" = "cp-db-${var.env}"
  }
  ingress = [
    {
      description      = ""
      cidr_blocks      = []
      from_port        = 5432
      to_port          = 5432
      ipv6_cidr_blocks = []
      prefix_list_ids  = []
      protocol         = "tcp"
      security_groups = concat(
        [
          aws_security_group.bastion.id,
          aws_security_group.slack_metrics_backend.id,
          aws_security_group.db_migrator.id,
          // 以下は、AWS 応用コースで使用
          aws_security_group.batch.id,
          aws_security_group.slack_metrics_lambda.id,
          aws_security_group.cp_rds_proxy.id,
        ],
        var.security_group_id_cp_k8s_cluster != null ? [var.security_group_id_cp_k8s_cluster] : []
      )
      self = false
    },
  ]
  egress = local.default_egress
  vpc_id = var.vpc_id
}

resource "aws_security_group" "bastion" {
  name = "cp-bastion-${var.env}"
  tags = {
    "Name" = "cp-bastion-${var.env}"
  }
  ingress = []
  egress  = local.default_egress
  vpc_id  = var.vpc_id
}

resource "aws_security_group" "nat" {
  name = "cp-nat-${var.env}"
  tags = {
    "Name" = "cp-nat-${var.env}"
  }
  ingress = [
    {
      description      = "Allow traffic from private subnets"
      cidr_blocks      = var.private_subnet_cidr_blocks
      from_port        = 0
      to_port          = 0
      protocol         = -1
      ipv6_cidr_blocks = []
      prefix_list_ids  = []
      security_groups  = []
      self             = false
    },
  ]
  egress = local.default_egress
  vpc_id = var.vpc_id
}

resource "aws_security_group" "media_compressor_compress_video" {
  name = "cp-media-compressor-compress-video-${var.env}"
  tags = {
    "Name" = "cp-media-compressor-compress-video-${var.env}"
  }
  ingress = []
  egress  = local.default_egress
  vpc_id  = var.vpc_id
}

// AWS 応用コースで使用。AWS Batch のデフォルトセキュリティグループ。
resource "aws_security_group" "batch" {
  name = "cp-batch-${var.env}"
  tags = {
    "Name" = "cp-batch-${var.env}"
  }
  ingress = []
  egress  = local.default_egress
  vpc_id  = var.vpc_id
}

resource "aws_security_group" "slack_metrics_lambda" {
  name = "cp-slack-metrics-lambda-${var.env}"
  tags = {
    "Name" = "cp-slack-metrics-lambda-${var.env}"
  }
  ingress = []
  egress  = local.default_egress
  vpc_id  = var.vpc_id
}

resource "aws_security_group" "cp_rds_proxy" {
  name = "cp-rds-proxy-${var.env}"
  tags = {
    "Name" = "cp-rds-proxy-${var.env}"
  }
  ingress = [
    {
      description      = ""
      cidr_blocks      = []
      from_port        = 5432
      to_port          = 5432
      ipv6_cidr_blocks = []
      prefix_list_ids  = []
      protocol         = "tcp"
      security_groups = [
        aws_security_group.slack_metrics_lambda.id,
      ]
      self = false
    },
  ]
  egress = local.default_egress
  vpc_id = var.vpc_id
}

resource "aws_security_group" "cost_api" {
  name = "cp-cost-api-${var.env}"
  tags = {
    "Name" = "cp-cost-api-${var.env}"
  }
  ingress = [
    {
      description      = ""
      cidr_blocks      = []
      from_port        = 8080
      to_port          = 8080
      ipv6_cidr_blocks = []
      prefix_list_ids  = []
      protocol         = "tcp"
      security_groups = [
        aws_security_group.alb_cp.id,
      ]
      self = false
    },
  ]
  egress = local.default_egress
  vpc_id = var.vpc_id
}
