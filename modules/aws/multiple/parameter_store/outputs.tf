output "image_tag_slack_metrics" {
  value = nonsensitive(aws_ssm_parameter.image_tag_slack_metrics.value)
}

output "image_tag_db_migrator" {
  value = nonsensitive(aws_ssm_parameter.image_tag_db_migrator.value)
}
