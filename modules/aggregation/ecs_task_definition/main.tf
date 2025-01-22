
resource "aws_ecs_task_definition" "slack_metrics_backend" {
  family                   = "slack-metrics-${var.env}"
  cpu                      = var.ecs_task_specs.slack_metrics.cpu
  memory                   = var.ecs_task_specs.slack_metrics.memory
  execution_role_arn       = var.ecs_task_execution_role_arn
  task_role_arn            = var.ecs_task_role_arn_slack_metrics
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]

  container_definitions = jsonencode([
    {
      name      = "app"
      image     = "${var.ecr_arn_slack_metrics}:latest"
      essential = true
      portMappings = [
        {
          hostPort      = 80
          containerPort = 8080
        }
      ]
      secrets = [
        {
          name      = "POSTGRES_MAIN_HOST"
          valueFrom = "${var.secrets_manager_arn_db_main_host}"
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
          awslogs-create-log-group = "true"
          awslogs-group            = "/ecs/slack-metrics-backend-${var.env}"
          awslogs-stream-prefix    = "ecs"
          awslogs-region           = "ap-southeast-1"
        }
      }
    }
  ])
}