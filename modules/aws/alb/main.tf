/************************************************************
Cloud Pratica main ALB
************************************************************/
resource "aws_lb" "main" {
  name               = "cp-alb-${var.env}"
  idle_timeout       = 120
  internal           = false
  ip_address_type    = "ipv4"
  load_balancer_type = "application"
  security_groups    = var.main.security_group_ids
  subnets            = var.main.subnet_ids
}

resource "aws_lb_listener" "main" {
  certificate_arn   = var.main.certificate_arn
  load_balancer_arn = aws_lb.main.arn
  port              = 443
  protocol          = "HTTPS"

  default_action {
    order = 1
    type  = "fixed-response"
    fixed_response {
      content_type = "text/plain"
      status_code  = "403"
      message_body = "403 forbidden"
    }
  }
}

resource "aws_lb_listener_rule" "slack_metrics_api" {
  listener_arn = aws_lb_listener.main.arn

  action {
    type             = "forward"
    order            = 1
    target_group_arn = var.main.target_group_arn_slack_metrics_api
  }

  condition {
    host_header {
      values = [var.main.slack_metrics_api_host]
    }
  }

  tags = {
    Name = "slack-metrics-api"
  }
}
