variable "certificate_arn" {
  type = string
}
variable "load_balancer_arn" {
  type = string
}
variable "default_target_group_arn" {
  type = string
}
variable "listener_rules" {
  type = list(object({
    target_group_arn = string
    host_header      = list(string)
    http_header      = list(string)
    path_pattern     = list(string)
  }))
  default = []
}
