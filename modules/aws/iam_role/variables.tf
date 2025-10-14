variable "env" {
  type = string
}
variable "region" {
  type = string
}
variable "account_id" {
  type = string
}
variable "allowed_read_only_account_ids" {
  type = list(string)
}
variable "allowed_power_user_account_ids" {
  type = list(string)
}
variable "allowed_administrator_account_ids" {
  type = list(string)
}
variable "oidc_github_actions_arn" {
  type = string
}

variable "datadog_aws_integration_external_id" {
  type    = string
  default = null
}

locals {
  github_organization_name = "cloud-pratica"
  allowed_repositories = [
    "cloud-pratica-backend",
  ]
  repository_full_paths = [
    for repository in local.allowed_repositories : "repo:${local.github_organization_name}/${repository}:*"
  ]
}

locals {
  allowed_read_only_account_ids     = length(var.allowed_read_only_account_ids) > 0 ? var.allowed_read_only_account_ids : [var.account_id]
  allowed_power_user_account_ids    = length(var.allowed_power_user_account_ids) > 0 ? var.allowed_power_user_account_ids : [var.account_id]
  allowed_administrator_account_ids = length(var.allowed_administrator_account_ids) > 0 ? var.allowed_administrator_account_ids : [var.account_id]
}

locals {
  // EKSのPod Identityを使うためのStatement
  pod_identity_statement = {
    Effect = "Allow"
    Principal = {
      Service = "pods.eks.amazonaws.com"
    }
    Action = [
      "sts:AssumeRole",
      "sts:TagSession"
    ]
  }
}

locals {
  // datadog社のAWS account id(JP)
  datadog_aws_account_id = "417141415827"
}
