variable "env" {
  type = string
}
variable "security_group_ids" {
  type = list(string)
}
variable "subnet_ids" {
  type = list(string)
}
variable "target_group_arn_slack_metrics_api" {
  type = string
}
variable "host_slack_metrics_api" {
  type = string
}
variable "certificate_arn" {
  type = string
}
