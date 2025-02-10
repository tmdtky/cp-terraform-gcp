variable "name" {}
variable "vpc_id" {}
variable "routes" {
  type = list(object({
    cidr_block                = string
    internet_gateway_id       = optional(string)
    nat_gateway_id            = optional(string)
    network_interface_id      = optional(string)
    vpc_peering_connection_id = optional(string)
  }))
}
variable "subnet_ids" {
  type = list(string)
}
