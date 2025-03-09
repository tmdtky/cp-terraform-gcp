/************************************************************
Slack Metrics
************************************************************/
resource "aws_scheduler_schedule_group" "slack_metrics" {
  name = "slack-metrics-${var.env}"
}

resource "aws_scheduler_schedule" "sync_workspaces" {
  name       = "sync-workspaces-${var.env}"
  group_name = aws_scheduler_schedule_group.slack_metrics.name
  flexible_time_window {
    mode = "OFF"
  }
  schedule_expression          = "cron(0 1 * * ? *)"
  schedule_expression_timezone = "Asia/Tokyo"
  target {
    role_arn = var.slack_metrics.iam_role_arn
    arn      = var.slack_metrics.ecs_cluster_arn
    ecs_parameters {
      enable_ecs_managed_tags = true
      launch_type             = "FARGATE"
      task_definition_arn     = var.slack_metrics.ecs_task_definition_arn_without_revision

      network_configuration {
        assign_public_ip = false
        security_groups  = [var.slack_metrics.security_group_id]
        subnets          = var.private_subnet_ids
      }
    }
    input = jsonencode({
      containerOverrides = [
        {
          name = "batch"
          environment = [
            {
              name  = "TYPE"
              value = "sync-workspaces"
            }
          ]
        }
      ]
    })
    retry_policy {
      maximum_event_age_in_seconds = 10800 # 3 hours
      maximum_retry_attempts       = 3
    }
  }
}

resource "aws_scheduler_schedule" "sync_users" {
  name       = "sync-users-${var.env}"
  group_name = aws_scheduler_schedule_group.slack_metrics.name
  flexible_time_window {
    mode = "OFF"
  }
  schedule_expression          = "cron(0 1 * * ? *)"
  schedule_expression_timezone = "Asia/Tokyo"
  target {
    role_arn = var.slack_metrics.iam_role_arn
    arn      = var.slack_metrics.ecs_cluster_arn
    ecs_parameters {
      enable_ecs_managed_tags = true
      launch_type             = "FARGATE"
      task_definition_arn     = var.slack_metrics.ecs_task_definition_arn_without_revision

      network_configuration {
        assign_public_ip = false
        security_groups  = [var.slack_metrics.security_group_id]
        subnets          = var.private_subnet_ids
      }
    }
    input = jsonencode({
      containerOverrides = [
        {
          name = "batch"
          environment = [
            {
              name  = "TYPE"
              value = "sync-users"
            }
          ]
        }
      ]
    })
    retry_policy {
      maximum_event_age_in_seconds = 10800 # 3 hours
      maximum_retry_attempts       = 3
    }
  }
  lifecycle {
    ignore_changes = [schedule_expression]
  }
}

/************************************************************
Cost Cutter
************************************************************/
resource "aws_scheduler_schedule_group" "cost_cutter" {
  name = "cost-cutter-${var.env}"
}

resource "aws_scheduler_schedule" "start_db_instance_cp" {
  name       = "start-db-instance-cp-${var.env}"
  group_name = aws_scheduler_schedule_group.cost_cutter.name

  schedule_expression          = "cron(45 1 ? * 2 *)"
  schedule_expression_timezone = "Asia/Tokyo"
  state                        = "ENABLED"
  flexible_time_window {
    mode = "OFF"
  }
  target {
    arn = "arn:aws:scheduler:::aws-sdk:rds:startDBInstance"
    input = jsonencode({
      DbInstanceIdentifier = local.rds_identifier_cloud_pratica
    })
    role_arn = var.cost_cutter.iam_role_arn
  }
}

resource "aws_scheduler_schedule" "stop_db_instance_cp" {
  name       = "stop-db-instance-cp-${var.env}"
  group_name = aws_scheduler_schedule_group.cost_cutter.name

  schedule_expression          = "cron(0 2 * * ? *)"
  schedule_expression_timezone = "Asia/Tokyo"
  state                        = "ENABLED"
  flexible_time_window {
    mode = "OFF"
  }
  target {
    arn = "arn:aws:scheduler:::aws-sdk:rds:stopDBInstance"
    input = jsonencode({
      DbInstanceIdentifier = local.rds_identifier_cloud_pratica
    })
    role_arn = var.cost_cutter.iam_role_arn
  }
}

resource "aws_scheduler_schedule" "stop_ec2_instances" {
  name       = "stop-ec2-instances-${var.env}"
  group_name = aws_scheduler_schedule_group.cost_cutter.name

  schedule_expression          = "cron(0 2 * * ? *)"
  schedule_expression_timezone = "Asia/Tokyo"
  state                        = "ENABLED"
  flexible_time_window {
    mode = "OFF"
  }
  target {
    arn = "arn:aws:scheduler:::aws-sdk:ec2:stopInstances"
    input = jsonencode({
      InstanceIds = var.cost_cutter.ec2_instance_ids
    })
    role_arn = var.cost_cutter.iam_role_arn
  }
}

resource "aws_scheduler_schedule" "scale_in_ecs_service_slack_metrics_api" {
  name       = "scale-in-ecs-service-slack-metrics-api-${var.env}"
  group_name = aws_scheduler_schedule_group.cost_cutter.name

  schedule_expression          = "cron(0 2 * * ? *)"
  schedule_expression_timezone = "Asia/Tokyo"
  state                        = "ENABLED"
  flexible_time_window {
    mode = "OFF"
  }
  target {
    arn = "arn:aws:scheduler:::aws-sdk:ecs:updateService"
    input = jsonencode({
      Cluster      = var.cost_cutter.ecs_cluster_arn_cloud_pratica
      DesiredCount = 0
      Service      = "slack-metrics-api-${var.env}"
    })
    role_arn = var.cost_cutter.iam_role_arn
  }
}
