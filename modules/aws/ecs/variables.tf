variable "env" {}
variable "cluster" {
  type = object({
    name                      = string
    enable_container_insights = bool
  })
}

variable "services" {
  type = list(object({
    name = string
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
