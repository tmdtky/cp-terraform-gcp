module "ecs_fargate_task" {
  source  = "DataDog/ecs-datadog/aws//modules/ecs_fargate"
  version = "1.0.3"

  # Datadog Configuration
  dd_api_key = var.dd_api_key
  dd_site    = var.dd_site

  dd_dogstatsd = {
    enabled = true
  }

  dd_apm = {
    enabled = true
  }

  dd_log_collection = {
    enabled = false # FireLensで送るため
  }

  # Task Configuration
  family                   = "cost-app-${var.env}"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "512"
  memory                   = "1024"
  execution_role = {
    arn = aws_iam_role.ecs_task_execution_role.arn
  }
  task_role = {
    arn = aws_iam_role.cost_backend.arn
  }
  container_definitions = jsonencode([
    {
      name      = "datadog-dogstatsd-app",
      image     = "ghcr.io/datadog/apps-dogstatsd:main",
      cpu       = 64
      memory    = 128
      essential = true,
    },
    ### FireLens Log Router ###
    {
      name      = "cost-service-log-router"
      image     = "public.ecr.aws/aws-observability/aws-for-fluent-bit:latest"
      cpu       = 64
      memory    = 128
      essential = true
      firelensConfiguration = {
        type = "fluentbit"
        options = {
          enable-ecs-log-metadata = "true"
          config-file-type        = "file"
          config-file-value       = "/fluent-bit/configs/parse-json.conf"
        }
      }
    },
    {
      name      = "cost-provider"
      image     = "${var.account_id}.dkr.ecr.${var.region}.amazonaws.com/cost-provider-${var.env}:${var.services["cost-provider"].image_tag}"
      cpu       = 128
      memory    = 256
      essential = true
      portMappings = [
        {
          hostPort      = 50051
          containerPort = 50051
        }
      ]
      environment = [
        {
          name  = "DD_API_KEY"
          value = var.dd_api_key
        },
        {
          name  = "DD_APP_KEY"
          value = var.dd_app_key
        },
        {
          name  = "DD_SITE"
          value = var.dd_site
        },
        {
          name  = "GOCONF"
          value = "/app/config/config.toml.tmpl"
        }
      ]
      logConfiguration = {
        logDriver = "awsfirelens"
        options = {
          Name           = "datadog"
          apikey         = var.dd_api_key
          Host           = "http-intake.logs.ap1.datadoghq.com"
          dd_service     = "cost-provider"
          dd_source      = "ecs"
          dd_tags        = "service:cost-provider,env:${var.env},version:0.0.5"
          dd_message_key = "msg"
          TLS            = "on"
          provider       = "ecs"
        }
      }
    },
    {
      name      = "cost-aggregator"
      image     = "${var.account_id}.dkr.ecr.${var.region}.amazonaws.com/cost-aggregator-${var.env}:${var.services["cost-aggregator"].image_tag}"
      cpu       = 128
      memory    = 256
      essential = true
      portMappings = [
        {
          hostPort      = 8080
          containerPort = 8080
        }
      ]
      environment = [
        {
          name  = "GOCONF"
          value = "/app/config/config.toml.tmpl"
        }
      ]
      logConfiguration = {
        logDriver = "awsfirelens"
        options = {
          Name           = "datadog"
          apikey         = var.dd_api_key
          Host           = "http-intake.logs.ap1.datadoghq.com"
          dd_service     = "cost-aggregator"
          dd_source      = "ecs"
          dd_tags        = "service:cost-aggregator,env:${var.env},version:0.0.5"
          dd_message_key = "msg"
          TLS            = "on"
          provider       = "ecs"
        }
      }
    }
  ])
}

resource "aws_iam_role" "ecs_task_execution_role" {
  name = "ecs-task-execution-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        },
        Action = "sts:AssumeRole"
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_execution_policy" {
  for_each = {
    task_execution = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
  }
  role       = aws_iam_role.ecs_task_execution_role.name
  policy_arn = each.value
}

resource "aws_iam_role" "cost_backend" {
  name = "cost-backend-${var.env}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect = "Allow",
      Principal = {
        Service = "ecs-tasks.amazonaws.com"
      },
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "task_policy" {
  for_each = {
    task_execution = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
  }
  role       = aws_iam_role.cost_backend.name
  policy_arn = each.value
}

resource "aws_iam_role_policy" "cost_backend_inline_policy" {
  name = "inline-cost-explorer-policy"
  role = aws_iam_role.cost_backend.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect = "Allow",
      Action = [
        "ce:GetCostAndUsage"
      ],
      Resource = "*"
    }]
  })
}


data "aws_ecs_cluster" "cloud_pratica_backend_stg" {
  cluster_name = "cloud-pratica-backend-${var.env}"
}

# ECS Service
resource "aws_ecs_service" "cost" {
  name                               = "cost-service"
  cluster                            = data.aws_ecs_cluster.cloud_pratica_backend_stg.arn
  task_definition                    = module.ecs_fargate_task.arn
  desired_count                      = 1
  enable_execute_command             = true
  enable_ecs_managed_tags            = true
  health_check_grace_period_seconds  = 0
  deployment_maximum_percent         = 200
  deployment_minimum_healthy_percent = 100
  capacity_provider_strategy {
    base              = 0
    capacity_provider = "FARGATE_SPOT"
    weight            = 1
  }
  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }
  deployment_controller {
    type = "ECS"
  }
  load_balancer {
    container_name   = "cost-aggregator"
    container_port   = 8080
    target_group_arn = aws_lb_target_group.cost_api.arn
  }

  network_configuration {
    assign_public_ip = false
    security_groups  = [data.aws_security_group.slack_metrics.id]
    subnets          = var.subnet_ids
  }
  lifecycle {
    ignore_changes = [
      # MEMO: コスト削減で落とすタイミングがあるため
      desired_count,
    ]
  }
}

data "aws_security_group" "slack_metrics" {
  name   = "cp-slack-metrics-backend-${var.env}"
  vpc_id = data.aws_vpc.cloud_pratica_stg.id
}


module "ecr_cost_aggregator" {
  source = "../../../aws/ecr_unit"
  name   = "cost-aggregator-${var.env}"
}

module "ecr_cost_provider" {
  source = "../../../aws/ecr_unit"
  name   = "cost-provider-${var.env}"
}

resource "null_resource" "push_images" {
  for_each = var.services

  depends_on = [module.ecr_cost_aggregator, module.ecr_cost_provider]

  triggers = {
    image_tag = each.value.image_tag
  }

  provisioner "local-exec" {
    command = <<EOT
      aws ecr get-login-password --region ${var.region} \
        | docker login --username AWS --password-stdin ${var.account_id}.dkr.ecr.${var.region}.amazonaws.com/${each.key}-${var.env}
      docker push ${var.account_id}.dkr.ecr.${var.region}.amazonaws.com/${each.key}-${var.env}:${each.value.image_tag}
    EOT
  }
}

data "aws_lb" "cloud_pratica" {
  name = "cp-alb-stg"
}

data "aws_lb_listener" "cp_https" {
  load_balancer_arn = data.aws_lb.cloud_pratica.arn
  port              = 443
}


data "aws_route53_zone" "zone" {
  name         = var.base_host
  private_zone = false
}

data "aws_vpc" "cloud_pratica_stg" {
  filter {
    name   = "tag:Name"
    values = ["cloud-pratica-stg"]
  }
}


resource "aws_route53_record" "record" {
  zone_id = data.aws_route53_zone.zone.id
  name    = var.cost_api_host
  type    = "A"
  alias {
    zone_id                = "Z14GRHDCWA56QT"
    name                   = "dualstack.${data.aws_lb.cloud_pratica.dns_name}"
    evaluate_target_health = true
  }
}

resource "aws_lb_target_group" "cost_api" {
  vpc_id               = data.aws_vpc.cloud_pratica_stg.id
  name                 = "cost-api-${var.env}"
  deregistration_delay = "115"
  port                 = 80
  protocol             = "HTTP"
  target_type          = "ip"

  health_check {
    enabled             = true
    healthy_threshold   = 3
    interval            = 10
    matcher             = "200"
    path                = "/api/health"
    port                = "traffic-port"
    protocol            = "HTTP"
    timeout             = 5
    unhealthy_threshold = 2
  }
}

resource "aws_lb_listener_rule" "cost_api" {
  listener_arn = data.aws_lb_listener.cp_https.arn

  action {
    type             = "forward"
    order            = 1
    target_group_arn = aws_lb_target_group.cost_api.arn
  }

  condition {
    host_header {
      values = [var.cost_api_host]
    }
  }

  tags = {
    Name = "cost-api"
  }
}
