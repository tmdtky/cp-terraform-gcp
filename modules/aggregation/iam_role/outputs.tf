output "instance_profile_cp_bastion" {
  value = aws_iam_instance_profile.cp_bastion_profile.name
}

output "role_arn_cp_slack_command_executor" {
  value = aws_iam_role.cp_slack_command_executor.arn
}
