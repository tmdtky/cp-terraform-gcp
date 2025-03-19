variable "env" {}
variable "slack_metrics" {
  type = object({
    cloudfront_distribution_arn = optional(string)
  })
}
