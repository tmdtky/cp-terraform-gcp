output "instance_profile_cp_bastion" {
  value = aws_iam_instance_profile.cp_bastion_profile.name
}

output "role_arn_cp_slack_command_executor" {
  value = aws_iam_role.cp_slack_command_executor.arn
}

output "role_arn_ecs_task_execution" {
  value = aws_iam_role.ecs_task_execution.arn
}

output "role_arn_cp_slack_metrics_backend" {
  value = aws_iam_role.cp_slack_metrics_backend.arn
}

output "role_arn_cp_ses_configuration_set" {
  value = aws_iam_role.cp_ses_configuration_set.arn
}

output "role_arn_cp_ses_log_firehose" {
  value = aws_iam_role.cp_ses_log_firehose.arn
}

output "role_arn_cp_db_migrator" {
  value = aws_iam_role.cp_db_migrator.arn
}
