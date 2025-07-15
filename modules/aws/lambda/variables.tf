variable "env" {}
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
    role_arn  = string
    image_uri = string
  })
}
