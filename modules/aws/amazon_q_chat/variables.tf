variable "env" {}
variable "slack_team_id" {}
variable "iam_role_arn_amazon_q_slack" {}

variable "ntf_alarm" {
  type = object({
    slack_channel_id = string
    sns_topic_arns   = list(string)
  })
}
