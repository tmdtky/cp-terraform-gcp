variable "env" {}
variable "main_certificate_arn" {}
variable "slack_metrics" {
  type = object({
    lambda_function_arn = string
    domain_name         = string
  })
}
