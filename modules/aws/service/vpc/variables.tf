variable "vpc_name" {}
variable "vpc_cidr_block" {}
variable "subnets" {
  type = list(object({
    name       = string
    cidr_block = string
    az         = string
    is_public  = bool
  }))
}
