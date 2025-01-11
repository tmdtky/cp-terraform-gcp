variable "env" {}
variable "slack_command_executor" {
  type = object({
    role_arn        = string
    image_uri       = string
    slack_bot_token = string
  })
}
