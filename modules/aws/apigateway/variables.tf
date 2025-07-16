variable "env" {}
variable "slack_metrics" {
  type = object({
    lambda_function_arn = string
  })
}
