resource "aws_ecs_cluster" "cluster" {
  name = var.cluster.name

  configuration {
    execute_command_configuration {
      logging = "DEFAULT"
    }
  }

  setting {
    name  = "containerInsights"
    value = var.cluster.enable_container_insights ? "enabled" : "disabled"
  }

  lifecycle {
    ignore_changes = [
      service_connect_defaults,
    ]
  }
}

// MEMO: ECSサービス本体については、cloud-pratica-backendリポジトリのecspressoで管理している。
// ここでは、ECSサービスの周辺設定のみを管理する。

resource "aws_appautoscaling_target" "appautoscaling_target" {
  for_each           = { for s in var.services : s.name => s if s.auto_scaling != null }
  service_namespace  = "ecs"
  resource_id        = "service/${aws_ecs_cluster.cluster.name}/${each.value.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  min_capacity       = each.value.auto_scaling.min_capacity
  max_capacity       = each.value.auto_scaling.max_capacity
}

resource "aws_appautoscaling_policy" "cpu" {
  for_each           = { for s in var.services : s.name => s if try(s.auto_scaling.cpu, null) != null }
  name               = "target-tracking-cpu"
  policy_type        = "TargetTrackingScaling"
  resource_id        = "service/${aws_ecs_cluster.cluster.name}/${each.value.name}"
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
  depends_on = [aws_appautoscaling_target.appautoscaling_target]
}

resource "aws_appautoscaling_policy" "memory" {
  for_each           = { for s in var.services : s.name => s if try(s.auto_scaling.memory, null) != null }
  name               = "target-tracking-memory"
  policy_type        = "TargetTrackingScaling"
  resource_id        = "service/${aws_ecs_cluster.cluster.name}/${each.value.name}"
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
  depends_on = [aws_appautoscaling_target.appautoscaling_target]
}
