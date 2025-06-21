module "ecs_fargate_task" {
  source  = "DataDog/ecs-datadog/aws//modules/ecs_fargate"
  version = "1.0.0"

  # Datadog Configuration
  dd_api_key_secret = {
    arn = "arn:aws:secretsmanager:ap-northeast-1:043309350350:secret:datadog-stg-uLsDKY"
  }
  dd_tags = "team:cont-p, owner:container-monitoring"

  dd_dogstatsd = {
    enabled = true
  }

  dd_apm = {
    enabled = true
  }

  dd_log_collection = {
    enabled = true
  }

  # Task Configuration
  network_mode             = "awsvpc"
  cpu                      = "256"
  memory                   = "512"
  family                   = "datadog-test-db-migrator-stg"
  //execution_role_arn       = var.ecs_task_execution_role_arn
  //task_role_arn            = var.ecs_task_role_arn_db_migrator
  container_definitions = jsonencode([
    {
      name      = "datadog-dogstatsd-app",
      image     = "ghcr.io/datadog/apps-dogstatsd:main",
      essential = false,
    },
    {
      name      = "datadog-apm-app",
      image     = "ghcr.io/datadog/apps-tracegen:main",
      essential = true,
    },
    {
      name      = "nginx"
      image     = "nginx:latest"
      essential = true
      portMappings = [{
        containerPort = 80
        protocol      = "tcp"
      }]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.nginx.name
          awslogs-region        = "ap-northeast-1"
          awslogs-stream-prefix = "nginx"
        }
      }
    }
  ])

  volumes = [
    {
      name = "example-storage"
    },
    {
      name = "other-storage"
    }
  ]
}

resource "aws_cloudwatch_log_group" "nginx" {
  name = "/ecs/nginx"
  retention_in_days = 7
}
