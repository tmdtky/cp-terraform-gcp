variable "name" {}
variable "instance_type" {
  type    = string
  default = "t2.nano"
}
variable "subnet_id" {}
variable "security_group_ids" {}
variable "iam_instance_profile" {}
variable "volume_size" {
  type    = number
  default = 8
}
variable "volume_type" {
  type    = string
  default = "gp3"
}
variable "enable_elastic_ip" {
  type    = bool
  default = false
}

locals {
  ami_amazon_linux_2023 = "ami-023ff3d4ab11b2525"
}