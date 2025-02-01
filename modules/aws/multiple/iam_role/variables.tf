variable "env" {}
variable "region" {}
variable "account_id" {}
variable "allowed_read_only_account_ids" {}
variable "allowed_power_user_account_ids" {}
variable "allowed_administrator_account_ids" {}
variable "cp_ses_configuration_set_arn" {}
variable "oidc_github_actions_arn" {}
locals {
  github_organization_name = "cloud-pratica"
  allowed_repositories = [
    "cloud-pratica-backend",
  ]
  repository_full_paths = [
    for repository in local.allowed_repositories : "repo:${local.github_organization_name}/${repository}:*"
  ]
}