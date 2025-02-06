resource "aws_lb" "alb" {
  name               = var.name
  idle_timeout       = var.idle_timeout
  internal           = false
  ip_address_type    = "ipv4"
  load_balancer_type = "application"
  security_groups    = var.security_group_ids
  subnets            = var.subnet_ids
  dynamic "access_logs" {
    for_each = var.access_log.enable ? [1] : []
    content {
      enabled = var.access_log.enabled
      bucket  = var.access_log.bucket
      prefix  = var.access_log.prefix
    }
  }
}

/************************************************************
https listener
************************************************************/

resource "aws_lb_listener" "https_listener" {
  count             = var.https_listener != null ? 1 : 0
  certificate_arn   = var.https_listener.certificate_arn
  load_balancer_arn = aws_lb.alb.arn
  port              = 443
  protocol          = "HTTPS"

  default_action {
    order            = 1
    target_group_arn = var.https_listener.default_target_group_arn
    type             = "forward"
  }
}

resource "aws_lb_listener_rule" "https_listener_rule" {
  for_each     = var.https_listener != null ? { for rule in var.https_listener.listener_rules : rule.target_group_arn => rule } : {}
  listener_arn = aws_lb_listener.https_listener[0].arn

  action {
    type             = "forward"
    target_group_arn = each.value.target_group_arn
  }

  condition {
    dynamic "host_header" {
      for_each = each.value.condition.host_header != null ? [1] : []
      content {
        values = each.value.condition.host_header
      }
    }
  }

  condition {
    dynamic "path_pattern" {
      for_each = each.value.condition.path_pattern != null ? [1] : []
      content {
        values = each.value.condition.path_pattern
      }
    }
  }

  condition {
    dynamic "http_header" {
      for_each = each.value.condition.http_header != null ? [1] : []
      content {
        http_header_name = each.value.condition.http_header.name
        values           = each.value.condition.http_header.values
      }
    }
  }
}

/************************************************************
http listener
************************************************************/

resource "aws_lb_listener" "http_listener" {
  count             = var.http_listener != null ? 1 : 0
  load_balancer_arn = aws_lb.alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    order            = 1
    target_group_arn = var.http_listener.default_target_group_arn
    type             = "forward"
  }
}

resource "aws_lb_listener_rule" "http_listener_rule" {
  for_each     = var.http_listener != null ? { for rule in var.http_listener.listener_rules : rule.target_group_arn => rule } : {}
  listener_arn = aws_lb_listener.http_listener[0].arn

  action {
    type             = "forward"
    target_group_arn = each.value.target_group_arn
  }

  condition {
    dynamic "host_header" {
      for_each = each.value.condition.host_header != null ? [1] : []
      content {
        values = each.value.condition.host_header
      }
    }
  }

  condition {
    dynamic "path_pattern" {
      for_each = each.value.condition.path_pattern != null ? [1] : []
      content {
        values = each.value.condition.path_pattern
      }
    }
  }

  condition {
    dynamic "http_header" {
      for_each = each.value.condition.http_header != null ? [1] : []
      content {
        http_header_name = each.value.condition.http_header.name
        values           = each.value.condition.http_header.values
      }
    }
  }
}

