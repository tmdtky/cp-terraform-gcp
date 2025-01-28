output "instance_profile_cp_bastion" {
  value = aws_iam_instance_profile.cp_bastion_profile.name
}

output "role_arn_cp_slack_command_executor" {
  value = aws_iam_role.cp_slack_command_executor.arn
}

output "role_arn_ecs_task_execution" {
  value = aws_iam_role.ecs_task_execution.arn
}

output "role_arn_slack_metrics_backend" {
  value = aws_iam_role.slack_metrics_backend.arn
}

output "role_arn_ses_configuration_set" {
  value = data.aws_iam_role.ses_configuration_set_role.arn
}

output "role_arn_ses_log_firehose" {
  value = data.aws_iam_role.ses_log_firehose_role.arn
}
