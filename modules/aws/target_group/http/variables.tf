variable "vpc_id" {}
variable "name" {}
variable "health_check" {
  type = object({
    matcher = string
    path    = string
  })
}