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
  cpu                      = "256"
  memory                   = "512"
  execution_role = {
    arn = aws_iam_role.ecs_task_execution_role.arn
  }
  task_role = {
    arn = aws_iam_role.nginx_task_role.arn
  }
  container_definitions = jsonencode([
    {
      name      = "datadog-dogstatsd-app",
      image     = "ghcr.io/datadog/apps-dogstatsd:main",
      essential = true,
    },
    {
      name      = "datadog-apm-app",
      image     = "ghcr.io/datadog/apps-tracegen:main",
      essential = true,
    },
    ### FireLens Log Router ###
    {
      name      = "cost-service-log-router"
      image     = "public.ecr.aws/aws-observability/aws-for-fluent-bit:latest"
      essential = true
      firelensConfiguration = {
        type = "fluentbit"
        options = {
          enable-ecs-log-metadata = "true"
        }
      }
      # for debug use
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = "/ecs/log-router"
          awslogs-region        = var.region
          awslogs-stream-prefix = "log-router"
        }
      }
    },
    {
      name      = "cost-provider"
      image     = "${var.account_id}.dkr.ecr.${var.region}.amazonaws.com/cost-provider-stg:${var.services["cost-provider"].image_tag}"
      essential = true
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
          dd_tags        = "env:${var.env}"
          TLS            = "on"
          provider       = "ecs"
        }
      }
    },
    {
      name      = "cost-aggregator"
      image     = "${var.account_id}.dkr.ecr.${var.region}.amazonaws.com/cost-aggregator-stg:${var.services["cost-aggregator"].image_tag}"
      essential = true
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.cost_aggregator.name
          awslogs-region        = var.region
          awslogs-stream-prefix = "cost-aggregator"
        }
      }
      logConfiguration = {
        logDriver = "awsfirelens"
        options = {
          Name           = "datadog"
          apikey         = var.dd_api_key
          Host           = "http-intake.logs.ap1.datadoghq.com"
          dd_service     = "cost-aggregator"
          dd_source      = "ecs"
          dd_tags        = "env:${var.env}"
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
      {
        "Effect": "Allow",
        "Action": [
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:CreateLogGroup"
        ],
        "Resource": "*"
      }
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

resource "aws_iam_role" "nginx_task_role" {
  name = "nginx-task-role"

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
  role       = aws_iam_role.nginx_task_role.name
  policy_arn = each.value
}

data "aws_ecs_cluster" "cloud_pratica_backend_stg" {
  cluster_name = "cloud-pratica-backend-stg"
}

data "aws_vpc" "cloud_pratica_stg" {
  filter {
    name   = "tag:Name"
    values = ["cloud-pratica-stg"]
  }
}

# ECS Service
resource "aws_ecs_service" "cost" {
  name            = "cost-service"
  cluster         = data.aws_ecs_cluster.cloud_pratica_backend_stg.arn
  task_definition = module.ecs_fargate_task.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    assign_public_ip = false
    security_groups  = [aws_security_group.ecs.id]
    subnets          = var.subnet_ids
  }

  #load_balancer 
}

resource "aws_security_group" "ecs" {
  name = "ecs-nginx-sg"
  tags = {
    "Name" = "ecs-nginx-sg"
  }
  vpc_id = data.aws_vpc.cloud_pratica_stg.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# listener rule
# target group

# ECR
module "ecr_cost_aggregator" {
  source = "../../../aws/ecr_unit"
  name   = "cost-aggregator-stg"
}

module "ecr_cost_provider" {
  source = "../../../aws/ecr_unit"
  name   = "cost-provider-stg"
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
        | docker login --username AWS --password-stdin ${var.account_id}.dkr.ecr.${var.region}.amazonaws.com/${each.key}-stg
      docker push ${var.account_id}.dkr.ecr.${var.region}.amazonaws.com/${each.key}-stg:${each.value.image_tag}
    EOT
  }
}
