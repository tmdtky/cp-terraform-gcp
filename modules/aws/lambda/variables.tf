variable "env" {}
variable "sf_order_calculator" {
  type = object({
    role_arn  = string
    image_uri = string
  })
}
