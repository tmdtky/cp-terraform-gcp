variable "project" {}
variable "name" {}
variable "dns_name" {}
variable "record_sets" {
  type = list(object({
    name   = string
    type   = string
    values = list(string)
    ttl    = optional(number, 300)
  }))
  default = []
}
