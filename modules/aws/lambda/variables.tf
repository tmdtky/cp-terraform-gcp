variable "env" {}
variable "aws_account_id" {}
variable "private_subnet_ids" {
  type = list(string)
}
variable "slack_bot_token" {}

variable "media_compressor_state_machine_arn" {}
variable "practice_lambda_calculate" {
  type = object({
    role_arn  = string
    image_uri = string
  })
}
variable "media_compressor_compress_image" {
  type = object({
    role_arn  = string
    image_uri = string
  })
}

variable "media_compressor_notify_result" {
  type = object({
    role_arn  = string
    image_uri = string
  })
}

variable "media_compressor_invoker" {
  type = object({
    role_arn            = string
    image_uri           = string
    trigger_bucket_name = string
  })
}

variable "slack_metrics" {
  type = object({
    role_arn          = string
    image_uri         = string
    security_group_id = string
    api_gateway_id    = optional(string)
    sqs_arn           = optional(string)
  })
}

variable "firehose_cwlogs_transformer" {
  type = object({
    role_arn  = string
    image_uri = string
  })
}
