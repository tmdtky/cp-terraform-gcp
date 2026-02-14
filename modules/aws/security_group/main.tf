/************************************************************
AWS 基礎コース
************************************************************/
resource "aws_security_group" "alb_cp" {
  name = "cp-alb-${var.env}"
  tags = {
    "Name" = "cp-alb-${var.env}"
  }
  vpc_id = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "alb_cp" {
  for_each = toset(["0.0.0.0/0"])

  security_group_id = aws_security_group.alb_cp.id
  cidr_ipv4         = each.value
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "alb_cp" {
  security_group_id = aws_security_group.alb_cp.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_security_group" "slack_metrics_backend" {
  name = "cp-slack-metrics-backend-${var.env}"
  tags = {
    "Name" = "cp-slack-metrics-backend-${var.env}"
  }
  vpc_id = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "slack_metrics_backend" {
  for_each = {
    alb_cp = aws_security_group.alb_cp.id
  }

  security_group_id            = aws_security_group.slack_metrics_backend.id
  referenced_security_group_id = each.value
  from_port                    = 8080
  to_port                      = 8080
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "slack_metrics_backend" {
  security_group_id = aws_security_group.slack_metrics_backend.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_security_group" "db_migrator" {
  name = "cp-db-migrator-${var.env}"
  tags = {
    "Name" = "cp-db-migrator-${var.env}"
  }
  vpc_id = var.vpc_id
}

resource "aws_vpc_security_group_egress_rule" "db_migrator" {
  security_group_id = aws_security_group.db_migrator.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_security_group" "db" {
  name = "cp-db-${var.env}"
  tags = {
    "Name" = "cp-db-${var.env}"
  }
  vpc_id = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "db" {
  for_each = merge(
    {
      bastion               = aws_security_group.bastion.id
      slack_metrics_backend = aws_security_group.slack_metrics_backend.id
      db_migrator           = aws_security_group.db_migrator.id
      // 以下は、AWS 応用コースで使用
      batch                = aws_security_group.batch.id
      slack_metrics_lambda = aws_security_group.slack_metrics_lambda.id
      cp_rds_proxy         = aws_security_group.cp_rds_proxy.id
    },
    // Kubernetes 応用コースで使用
    var.security_group_id_cp_k8s_cluster != null ? { cp_k8s_cluster = var.security_group_id_cp_k8s_cluster } : {}
  )

  security_group_id            = aws_security_group.db.id
  referenced_security_group_id = each.value
  from_port                    = 5432
  to_port                      = 5432
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "db" {
  security_group_id = aws_security_group.db.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_security_group" "nat" {
  name = "cp-nat-${var.env}"
  tags = {
    "Name" = "cp-nat-${var.env}"
  }
  vpc_id = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "nat" {
  for_each = toset(var.private_subnet_cidr_blocks)

  security_group_id = aws_security_group.nat.id
  description       = "Allow traffic from private subnets"
  cidr_ipv4         = each.value
  ip_protocol       = "-1"
}

resource "aws_vpc_security_group_egress_rule" "nat" {
  security_group_id = aws_security_group.nat.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

/************************************************************
AWS 実践コース
************************************************************/
resource "aws_security_group" "bastion" {
  name = "cp-bastion-${var.env}"
  tags = {
    "Name" = "cp-bastion-${var.env}"
  }
  vpc_id = var.vpc_id
}

resource "aws_vpc_security_group_egress_rule" "bastion" {
  security_group_id = aws_security_group.bastion.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}


/************************************************************
AWS 応用コース
************************************************************/
resource "aws_security_group" "media_compressor_compress_video" {
  name = "cp-media-compressor-compress-video-${var.env}"
  tags = {
    "Name" = "cp-media-compressor-compress-video-${var.env}"
  }
  vpc_id = var.vpc_id
}

resource "aws_vpc_security_group_egress_rule" "media_compressor_compress_video" {
  security_group_id = aws_security_group.media_compressor_compress_video.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_security_group" "slack_metrics_lambda" {
  name = "cp-slack-metrics-lambda-${var.env}"
  tags = {
    "Name" = "cp-slack-metrics-lambda-${var.env}"
  }
  vpc_id = var.vpc_id
}

resource "aws_vpc_security_group_egress_rule" "slack_metrics_lambda" {
  security_group_id = aws_security_group.slack_metrics_lambda.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_security_group" "cp_rds_proxy" {
  name = "cp-rds-proxy-${var.env}"
  tags = {
    "Name" = "cp-rds-proxy-${var.env}"
  }
  vpc_id = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "cp_rds_proxy" {
  for_each = {
    slack_metrics_lambda = aws_security_group.slack_metrics_lambda.id
  }

  security_group_id            = aws_security_group.cp_rds_proxy.id
  referenced_security_group_id = each.value
  from_port                    = 5432
  to_port                      = 5432
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "cp_rds_proxy" {
  security_group_id = aws_security_group.cp_rds_proxy.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

/************************************************************
AWS 道場コース
************************************************************/
resource "aws_security_group" "batch" {
  name = "cp-batch-${var.env}"
  tags = {
    "Name" = "cp-batch-${var.env}"
  }
  vpc_id = var.vpc_id
}

resource "aws_vpc_security_group_egress_rule" "batch" {
  security_group_id = aws_security_group.batch.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

/************************************************************
Datadog コース
************************************************************/

resource "aws_security_group" "cost_api" {
  name = "cp-cost-api-${var.env}"
  tags = {
    "Name" = "cp-cost-api-${var.env}"
  }
  vpc_id = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "cost_api" {
  for_each = {
    alb_cp = aws_security_group.alb_cp.id
  }

  security_group_id            = aws_security_group.cost_api.id
  referenced_security_group_id = each.value
  from_port                    = 8080
  to_port                      = 8080
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "cost_api" {
  security_group_id = aws_security_group.cost_api.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}
