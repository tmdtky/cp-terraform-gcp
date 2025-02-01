variable "region" {
  type = string
}

variable "env" {
  type = string
}

variable "domain" {
  type        = string
  description = "メールドメイン ex) cloud-pratica.com"
}

variable "identifier" {
  type        = string
  description = "メールドメインの識別子 ex) cp"
}

variable "mail_from_domain_prefix" {
  type        = string
  description = "カスタム MAIL FROM ドメインのプレフィックス ex) mail"
}

/************************************************************
Route53 Zone
************************************************************/
variable "route53_zone_id" {}

/************************************************************
S3 Bucket for SES Log
************************************************************/
variable "ses_log_bucket_arn" {}

/************************************************************
IAM Role for SES Configuration Set
************************************************************/
variable "ses_configuration_set_role_arn" {}

/************************************************************
IAM Role for Firehose for SES Log
************************************************************/
variable "ses_log_firehose_role_arn" {}
