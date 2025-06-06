variable "env" {}
variable "slack_metrics" {
  type = object({
    cloudfront_distribution_arn = optional(string)
  })
  default = {
    cloudfront_distribution_arn = null
  }
}
variable "kirara" {
  type = object({
    cloudfront_distribution_arn = optional(string)
  })
  default = {
    cloudfront_distribution_arn = null
  }
}
