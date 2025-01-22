variable "env" {}
variable "cluster" {
  type = object({
    name                         = string
    is_enable_container_insights = bool
  })
}

variable "services" {
  type = list(object({
    name            = string
    launch_type     = string
    desired_count   = number
    task_definition = string
    load_balancers = optional(list(object({
      target_group_arn = string
      container_name   = string
      container_port   = number
    })))
    security_groups                    = list(string)
    subnets                            = list(string)
    deployment_maximum_percent         = number
    deployment_minimum_healthy_percent = number
    enable_execute_command             = bool
    auto_scaling = optional(object({
      min_capacity = number
      max_capacity = number
      cpu = optional(object({
        target_value = number
      }))
      memory = optional(object({
        target_value = number
      }))
    }))
    service_discovery_arn = optional(string)
  }))
}
