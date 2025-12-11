variable "project" {}
variable "name" {}
variable "entries" {
  type = list(object({
    name           = string
    hostname       = string
    certificate_id = string
  }))
}
