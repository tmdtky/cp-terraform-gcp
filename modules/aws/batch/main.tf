/************************************************************
コンピューティング環境
************************************************************/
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

/************************************************************
ジョブキュー
************************************************************/
resource "aws_batch_job_queue" "slack_metrics" {
  name     = "slack-metrics-${var.env}"
  state    = "ENABLED"
  priority = 0

  compute_environment_order {
    order               = 1
    compute_environment = aws_batch_compute_environment.fargate_spot.arn
  }

  compute_environment_order {
    order               = 2
    compute_environment = aws_batch_compute_environment.fargate.arn
  }

  job_state_time_limit_action {
    reason           = "MISCONFIGURATION:COMPUTE_ENVIRONMENT_MAX_RESOURCE"
    state            = "RUNNABLE"
    max_time_seconds = 600
    action           = "CANCEL"
  }

  job_state_time_limit_action {
    reason           = "MISCONFIGURATION:JOB_RESOURCE_REQUIREMENT"
    state            = "RUNNABLE"
    max_time_seconds = 600
    action           = "CANCEL"
  }

  job_state_time_limit_action {
    reason           = "CAPACITY:INSUFFICIENT_INSTANCE_CAPACITY"
    state            = "RUNNABLE"
    max_time_seconds = 600
    action           = "CANCEL"
  }
}
