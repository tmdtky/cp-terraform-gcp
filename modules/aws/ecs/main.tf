resource "aws_ecs_cluster" "cluster" {
  name = var.cluster.name

  configuration {
    execute_command_configuration {
      logging = "DEFAULT"
    }
  }

  setting {
    name  = "containerInsights"
    value = var.cluster.is_enable_container_insights ? "enabled" : "disabled"
  }

  lifecycle {
    ignore_changes = [
      service_connect_defaults,
    ]
  }
}

resource "aws_ecs_service" "service" {
  for_each = { for s in var.services : s.name => s }

  name                               = "${var.env}-${each.value.name}-service"
  cluster                            = aws_ecs_cluster.cluster.arn
  deployment_maximum_percent         = each.value.deployment_maximum_percent
  deployment_minimum_healthy_percent = each.value.deployment_minimum_healthy_percent
  desired_count                      = each.value.desired_count
  enable_ecs_managed_tags            = true
  enable_execute_command             = each.value.enable_execute_command
  health_check_grace_period_seconds  = 0
  propagate_tags                     = "NONE"
  scheduling_strategy                = "REPLICA"
  task_definition                    = each.value.task_definition

  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  deployment_controller {
    type = "ECS"
  }

  dynamic "load_balancer" {
    for_each = each.value.load_balancers != null ? each.value.load_balancers : []
    content {
      container_name   = load_balancer.value.container_name
      container_port   = load_balancer.value.container_port
      target_group_arn = load_balancer.value.target_group_arn
    }
  }

  capacity_provider_strategy {
    base              = 0
    capacity_provider = each.value.launch_type
    weight            = 1
  }

  network_configuration {
    assign_public_ip = false
    security_groups  = each.value.security_group_ids
    subnets          = each.value.subnet_ids
  }
  dynamic "service_registries" {
    for_each = each.value.service_discovery_arn != null ? [each.value.service_discovery_arn] : []
    content {
      registry_arn = each.value.service_discovery_arn
    }
  }
}

resource "aws_appautoscaling_target" "appautoscaling_target" {
  for_each           = { for s in var.services : s.name => s if s.auto_scaling != null }
  service_namespace  = "ecs"
  resource_id        = "service/${aws_ecs_cluster.cluster.name}/${aws_ecs_service.service[each.value.name].name}"
  scalable_dimension = "ecs:service:DesiredCount"
  min_capacity       = each.value.auto_scaling.min_capacity
  max_capacity       = each.value.auto_scaling.max_capacity
}

resource "aws_appautoscaling_policy" "cpu" {
  for_each           = { for s in var.services : s.name => s if try(s.auto_scaling.cpu, null) != null }
  name               = "target_tracking_cpu"
  policy_type        = "TargetTrackingScaling"
  resource_id        = "service/${aws_ecs_cluster.cluster.name}/${aws_ecs_service.service[each.value.name].name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"

  target_tracking_scaling_policy_configuration {
    disable_scale_in   = false
    scale_out_cooldown = 60
    scale_in_cooldown  = 300
    target_value       = each.value.auto_scaling.cpu.target_value

    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
  }
}

resource "aws_appautoscaling_policy" "memory" {
  for_each           = { for s in var.services : s.name => s if try(s.auto_scaling.memory, null) != null }
  name               = "target_tracking_memory"
  policy_type        = "TargetTrackingScaling"
  resource_id        = "service/${aws_ecs_cluster.cluster.name}/${aws_ecs_service.service[each.value.name].name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"

  target_tracking_scaling_policy_configuration {
    disable_scale_in   = false
    scale_out_cooldown = 60
    scale_in_cooldown  = 300
    target_value       = each.value.auto_scaling.memory.target_value

    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageMemoryUtilization"
    }
  }
}
