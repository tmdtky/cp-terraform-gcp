resource "aws_chatbot_slack_channel_configuration" "ntf_alarm" {
  configuration_name          = "ntf-alarm-${var.env}"
  guardrail_policy_arns       = ["arn:aws:iam::aws:policy/ReadOnlyAccess"]
  iam_role_arn                = var.iam_role_arn_amazon_q_slack
  region                      = "ap-northeast-1"
  slack_team_id               = var.slack_team_id
  slack_channel_id            = var.ntf_alarm.slack_channel_id
  sns_topic_arns              = var.ntf_alarm.sns_topic_arns
  user_authorization_required = false
}
