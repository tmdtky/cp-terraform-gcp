/************************************************************
slack metrics
************************************************************/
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
      image     = "${var.ecr_url_slack_metrics}"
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
          valueFrom = "${var.secrets_manager_arn_db_main_instance}:host::"
        },
        {
          name      = "POSTGRES_MAIN_USER"
          valueFrom = "${var.secrets_manager_arn_db_main_instance}:operator_user::"
        },
        {
          name      = "POSTGRES_MAIN_PASSWORD"
          valueFrom = "${var.secrets_manager_arn_db_main_instance}:operator_password::"
        },
      ]
      environmentFiles = [
        {
          type  = "s3"
          value = "${var.arn_cp_config_bucket}/slack-metrics-${var.env}.env"
        }
      ]
      healthCheck = {
        command     = ["CMD-SHELL", "curl -f http://localhost:8080/api/health || exit 1"]
        interval    = 30
        timeout     = 5
        startPeriod = 0
        retries     = 3
      }
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-create-group  = "true"
          awslogs-group         = "/ecs/slack-metrics-${var.env}"
          awslogs-stream-prefix = "ecs"
          awslogs-region        = "ap-northeast-1"
        }
      }
    }
  ])
}