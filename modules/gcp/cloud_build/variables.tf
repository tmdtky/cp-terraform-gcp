variable "env" {}
variable "project" {}
variable "service_account_email" {}
variable "trigger_branch" {
  type    = string
  default = "develop"
}
variable "enable" {
  type    = bool
  default = true
}
variable "git_repository_link" {
  type = string
}
