variable "env" {}
variable "practice_lambda_calculate" {
  type = object({
    role_arn  = string
    image_uri = string
  })
}
