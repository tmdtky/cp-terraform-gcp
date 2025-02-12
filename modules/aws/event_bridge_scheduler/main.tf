resource "aws_scheduler_schedule_group" "slack_metrics" {
  name = "slack-metrics-${var.env}"
}

resource "aws_scheduler_schedule" "sync_workspace" {
  name = "sync-workspace-${var.env}"
  flexible_time_window {
    mode = "OFF"
  }
  schedule_expression          = "cron(0 1 * * ? *)"
  schedule_expression_timezone = "Asia/Tokyo"
  target {
    role_arn = var.iam_role_arn_scheduler_execution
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
          name    = "batch"
          command = ["sh", "-c", "./main -wid=1"]
          environment = [
            {
              name  = "MODE"
              value = "batch"
            },
            {
              name  = "TYPE"
              value = "sync-workspace"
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
