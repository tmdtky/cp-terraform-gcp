
resource "aws_lb_listener" "listener" {
  certificate_arn   = var.certificate_arn
  load_balancer_arn = var.load_balancer_arn
  port              = 443
  protocol          = "HTTPS"

  default_action {
    order            = 1
    target_group_arn = var.default_target_group_arn
    type             = "forward"
  }
}

resource "aws_lb_listener_rule" "listener_rule" {
  for_each     = { for rule in var.listener_rules : rule.target_group_arn => rule }
  listener_arn = aws_lb_listener.listener.arn

  action {
    type             = "forward"
    target_group_arn = each.value.target_group_arn
  }

  dynamic "condition" {
    for_each = each.value.host_header
    content {
      host_header {
        values = lookup(condition.value, "values", null)
      }
    }
  }

  dynamic "condition" {
    for_each = each.value.http_header
    content {
      http_header {
        http_header_name = lookup(condition.value, "http_header_name", null)
        values           = lookup(condition.value, "values", null)
      }
    }
  }

  dynamic "condition" {
    for_each = each.value.path_pattern
    content {
      path_pattern {
        values = lookup(condition.value, "values", null)
      }
    }
  }
}
