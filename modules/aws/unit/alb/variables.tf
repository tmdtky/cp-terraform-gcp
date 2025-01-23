variable "name" {}
variable "idle_timeout" {
  type    = number
  default = 120
}
variable "security_group_ids" {
  type = list(string)
}
variable "subnet_ids" {
  type = list(string)
}
variable "access_log" {
  type = object({
    enabled = bool
    bucket  = string
    prefix  = string
  })
  default = null
}
