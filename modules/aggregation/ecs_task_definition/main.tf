/************************************************************
slack metrics
************************************************************/
data "aws_ssm_parameter" "slack_metrics_image_tag" {
  name = "image-tag-slack-metrics-${var.env}"
}

resource "aws_ecs_task_definition" "slack_metrics" {
  family                   = "slack-metrics-${var.env}"
  cpu                      = var.ecs_task_specs.slack_metrics.cpu
  memory                   = var.ecs_task_specs.slack_metrics.memory
  execution_role_arn       = var.ecs_task_execution_role_arn
  task_role_arn            = var.ecs_task_role_arn_slack_metrics
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]

  container_definitions = jsonencode([
    {
      name      = "slack-metrics-app"
      image     = "${var.ecr_arn_slack_metrics}:${data.aws_ssm_parameter.slack_metrics_image_tag.value}"
      essential = true
      portMappings = [
        {
          hostPort      = 8080
          containerPort = 8080
        }
      ]
      secrets = [
        {
          name      = "POSTGRES_MAIN_HOST"
          valueFrom = "${var.secrets_manager_arn_db_host_main_instance}"
        },
        {
          name      = "POSTGRES_MAIN_USER"
          valueFrom = "${var.secrets_manager_arn_db_user_slack_metrics}:user::"
        },
        {
          name      = "POSTGRES_MAIN_PASSWORD"
          valueFrom = "${var.secrets_manager_arn_db_user_slack_metrics}:password::"
        },
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = "/ecs/slack-metrics-${var.env}"
          awslogs-stream-prefix = "ecs"
          awslogs-region        = "ap-northeast-1"
        }
      }
    }
  ])
}