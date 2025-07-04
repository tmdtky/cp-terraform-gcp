variable "env" {}
variable "slack_bot_token" {}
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
