variable "env" {
  type = string
}
variable "eso_role_arn" {
  type = string
}
variable "db_migrator_role_arn" {
  type = string
}
variable "slack_metrics_backend_role_arn" {
  type = string
}

locals {
  cluster_name_cp = "cloud-pratica-${var.env}"
}
