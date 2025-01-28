variable "region" {
  type        = string
  description = "リージョン"
}

variable "env" {
  type        = string
  description = "環境"
}

variable "domain" {
  type        = string
  description = "SESドメイン名"
}

variable "mail_from_domain_prefix" {
  type        = string
  description = "SESドメインのメールアドレスのプレフィックス"
}

/************************************************************
SES Configuration Set
************************************************************/
variable "ses_configuration_set_role_arn" {}

/************************************************************
Firehose for SES Log
************************************************************/
variable "ses_log_firehose_role_arn" {}
