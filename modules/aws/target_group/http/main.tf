
resource "aws_lb_target_group" "target_group" {
  vpc_id                            = var.vpc_id
  name                              = var.name
  deregistration_delay              = "300"
  ip_address_type                   = "ipv4"
  load_balancing_algorithm_type     = "round_robin"
  load_balancing_cross_zone_enabled = "use_load_balancer_configuration"
  port                              = 80
  protocol                          = "HTTP"
  protocol_version                  = "HTTP1"
  slow_start                        = 0
  target_type                       = "ip"

  health_check {
    enabled             = true
    healthy_threshold   = 5
    interval            = 30
    matcher             = var.health_check.matcher
    path                = var.health_check.path
    port                = "traffic-port"
    protocol            = "HTTP"
    timeout             = 25
    unhealthy_threshold = 2
  }
}
