variable "env" {
  type = string
}

variable "name" {
  type        = string
  description = "ALB name"
}
variable "idle_timeout" {
  type        = number
  default     = 120
  description = "ALB idle timeout"
}
variable "access_log" {
  type = object({
    enable = bool
    bucket = string
    prefix = string
  })
  default = {
    enable = false
    bucket = ""
    prefix = ""
  }
}
variable "security_group_ids" {
  type = list(string)
}
variable "subnet_ids" {
  type = list(string)
}
variable "https_listener" {
  type = object({
    certificate_arn          = string
    default_target_group_arn = string
    listener_rules = list(object({
      name             = string
      priority         = number
      target_group_arn = string
      condition = object({
        host_header = optional(list(string))
        http_header = optional(object({
          name   = string
          values = list(string)
        }))
        path_pattern = optional(list(string))
      })
    }))
  })
  default = null
}
variable "http_listener" {
  type = object({
    default_target_group_arn = string
    listener_rules = list(object({
      name             = string
      priority         = number
      target_group_arn = string
      condition = object({
        host_header = optional(list(string))
        http_header = optional(object({
          name  = string
          value = list(string)
        }))
        path_pattern = optional(list(string))
      })
    }))
  })
  default = null
}