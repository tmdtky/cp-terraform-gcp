variable "name" {
  type = string
}
variable "instance_type" {
  type    = string
  default = "t2.micro"
}
variable "subnet_id" {
  type = string
}
variable "security_group_ids" {
  type = list(string)
}
variable "iam_instance_profile" {
  type = string
}
variable "source_dest_check" {
  type    = bool
  default = true
}
variable "volume_size" {
  type    = number
  default = 8
}
variable "volume_type" {
  type    = string
  default = "gp3"
}
locals {
  ami_amazon_linux_2023 = "ami-023ff3d4ab11b2525"
}
