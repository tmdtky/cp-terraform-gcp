module "ecs_fargate_task" {
  source  = "DataDog/ecs-datadog/aws//modules/ecs_fargate"
  version = "1.0.0"

  # Datadog Configuration
  dd_api_key = var.dd_api_key
  dd_site    = var.dd_site
  dd_tags    = "team:cont-p, owner:container-monitoring"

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
  family                   = "nginx-with-datadog-${var.env}"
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
  name              = "/ecs/nginx"
  retention_in_days = 7
}

resource "aws_iam_role" "ecs_task_execution_role" {
  name = "ecs-task-execution-role"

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

resource "aws_iam_policy" "secrets_manager_read" {
  name = "secrets-manager-read-datadog-${var.env}"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}


resource "aws_iam_role_policy_attachment" "ecs_execution_policy" {
  for_each = {
    secrets_manager = aws_iam_policy.secrets_manager_read.arn
    task_execution  = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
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
    secrets_manager = aws_iam_policy.secrets_manager_read.arn
    task_execution  = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
  }
  role       = aws_iam_role.nginx_task_role.name
  policy_arn = each.value
}

# ECS Service
resource "aws_ecs_service" "nginx" {
  name            = "nginx-service"
  cluster         = "arn:aws:ecs:ap-northeast-1:043309350350:cluster/cloud-pratica-backend-stg"
  task_definition = module.ecs_fargate_task.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    assign_public_ip = false
    security_groups  = [aws_security_group.ecs.id]
    subnets = [
      "subnet-05aef5ef8dcb5f699",
      "subnet-0d8c2e552d6152744",
    ]
  }

  #load_balancer {
  #  target_group_arn = aws_lb_target_group.nginx.arn
  #  container_name   = "nginx"
  #  container_port   = 80
  #}

  #depends_on = [aws_lb_listener.nginx]
}

# Security Group の定義（ルールなし）
resource "aws_security_group" "ecs" {
  name = "ecs-nginx-sg"
  tags = {
    "Name" = "ecs-nginx-sg"
  }
  vpc_id = "vpc-0f4ce87dcdd55e341"

  # 外部からのHTTPアクセス
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # outbound
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 自身からの DogStatsD (UDP 8125)
resource "aws_security_group_rule" "allow_dogstatsd" {
  type                     = "ingress"
  from_port                = 8125
  to_port                  = 8125
  protocol                 = "udp"
  source_security_group_id = aws_security_group.ecs.id
  security_group_id        = aws_security_group.ecs.id
}

# 自身からの APM (TCP 8126)
resource "aws_security_group_rule" "allow_apm" {
  type                     = "ingress"
  from_port                = 8126
  to_port                  = 8126
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.ecs.id
  security_group_id        = aws_security_group.ecs.id
}

# 自身からの gRPC ヘルスチェック (TCP 17123)
resource "aws_security_group_rule" "allow_grpc_health" {
  type                     = "ingress"
  from_port                = 17123
  to_port                  = 17123
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.ecs.id
  security_group_id        = aws_security_group.ecs.id
}

#
## ALB
#resource "aws_lb" "nginx" {
#  name               = "nginx-alb"
#  internal           = false
#  load_balancer_type = "application"
#  security_groups    = [aws_security_group.ecs_nginx_sg.id]
#  subnets            = var.subnet_ids
#}
#
#resource "aws_lb_target_group" "nginx" {
#  name     = "nginx-tg"
#  port     = 80
#  protocol = "HTTP"
#  vpc_id   = var.vpc_id
#
#  health_check {
#    path                = "/"
#    protocol            = "HTTP"
#    matcher             = "200"
#    interval            = 30
#    timeout             = 5
#    healthy_threshold   = 2
#    unhealthy_threshold = 2
#  }
#}
#
#resource "aws_lb_listener" "nginx" {
#  load_balancer_arn = aws_lb.nginx.arn
#  port              = 80
#  protocol          = "HTTP"
#
#  default_action {
#    type             = "forward"
#    target_group_arn = aws_lb_target_group.nginx.arn
#  }
#}


