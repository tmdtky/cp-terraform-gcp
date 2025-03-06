variable "env" {
  type = string
}

variable "region" {
  type    = string
  default = "ap-northeast-1"
}

variable "domain" {
  type        = string
  description = "メールドメイン ex) cloud-pratica.com"
}

variable "identifier" {
  type        = string
  description = "AWSリソースにつける識別子。 ex) cp"
}

variable "mail_from_domain_prefix" {
  type        = string
  description = "カスタム MAIL FROM ドメインのプレフィックス ex) mail"
}

variable "log_config" {
  type = object({
    enable            = bool
    bucket_arn        = string
    firehose_role_arn = string
  })
  default = {
    enable            = false
    bucket_arn        = ""
    firehose_role_arn = ""
  }
}
