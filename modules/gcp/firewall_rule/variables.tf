variable "env" {}
variable "project" {}
variable "vpc_id_cloud_pratica" {}
variable "cloud_sql_ip_range" {
  type = string
}
variable "service_accounts" {
  type = object({
    slack_metrics_backend = string
    db_migrator           = string
    bastion               = string
  })
}

