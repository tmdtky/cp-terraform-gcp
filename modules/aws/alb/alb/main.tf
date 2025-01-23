resource "aws_lb" "alb" {
  name               = var.name
  idle_timeout       = var.idle_timeout
  internal           = false
  ip_address_type    = "ipv4"
  load_balancer_type = "application"
  security_groups    = var.security_group_ids
  subnets            = var.subnet_ids
  dynamic "access_logs" {
    for_each = var.access_log != null ? [1] : []
    content {
      enabled = var.access_log.enabled
      bucket  = var.access_log.bucket
      prefix  = var.access_log.prefix
    }
  }
}
