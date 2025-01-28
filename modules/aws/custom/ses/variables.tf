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
