resource "aws_sns_topic" "ntf_alarm" {
  name = "ntf-alarm-${var.env}"
  policy = jsonencode({
    Statement = [{
      Action = [
        "SNS:Publish",
        "SNS:RemovePermission",
        "SNS:SetTopicAttributes",
        "SNS:DeleteTopic",
        "SNS:ListSubscriptionsByTopic",
        "SNS:GetTopicAttributes",
        "SNS:AddPermission",
        "SNS:Subscribe"
      ]
      Condition = {
        StringEquals = {
          "AWS:SourceAccount" = var.account_id
        }
      }
      Effect = "Allow"
      Principal = {
        AWS = "*"
      }
      Resource = "arn:aws:sns:ap-northeast-1:${var.account_id}:ntf-alarm-${var.env}"
    }]
    Version = "2008-10-17"
  })
  region = "ap-northeast-1"
}
