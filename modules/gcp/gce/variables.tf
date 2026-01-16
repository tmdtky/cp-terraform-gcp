variable "env" {}
variable "project" {}
variable "vpc_link" {}
variable "subnet_link_tokyo_1" {}

variable "bastion" {
  type = object({
    service_account_email = string
    machine_type          = optional(string, "e2-micro")
    image                 = optional(string, "https://www.googleapis.com/compute/v1/projects/debian-cloud/global/images/debian-12-bookworm-v20260114")
  })
}

locals {
  oauth_token_scope           = "https://www.googleapis.com/auth/cloud-platform"
  cloud_sql_connection_string = "${var.project}:asia-northeast1:cloud-pratica-${var.env}"
}
