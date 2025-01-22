output "image_tag_slack_metrics" {
  value = nonsensitive(aws_ssm_parameter.image_tag_slack_metrics.value)
}
