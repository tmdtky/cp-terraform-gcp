variable "env" {}
variable "enable_argocd_github_private_key" {
  type    = bool
  default = false
}
variable "enable_argocd_github_oidc" {
  type    = bool
  default = false
}
variable "enable_grafana_github_oidc" {
  type    = bool
  default = false
}
variable "enable_db_slack_metrics" {
  type    = bool
  default = false
}
variable "enable_datadog_keys" {
  type    = bool
  default = false
}
