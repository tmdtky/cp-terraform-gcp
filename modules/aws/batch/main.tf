resource "aws_batch_compute_environment" "fargate_spot" {
  name  = "fargate-spot-${var.env}"
  type  = "MANAGED"
  state = "ENABLED"

  compute_resources {
    type               = "FARGATE_SPOT"
    max_vcpus          = 256
    subnets            = var.private_subnet_ids
    security_group_ids = [var.default_security_group_id]
  }
}

resource "aws_batch_compute_environment" "fargate" {
  name  = "fargate-${var.env}"
  type  = "MANAGED"
  state = "ENABLED"

  compute_resources {
    type               = "FARGATE"
    max_vcpus          = 256
    subnets            = var.private_subnet_ids
    security_group_ids = [var.default_security_group_id]
  }
}

