/************************************************************
slack-command-executor
************************************************************/
# resource "aws_lambda_function" "slack_command_executor" {
#   function_name = "slack-command-executor-${var.env}"
#   role          = var.slack_command_executor.role_arn
#   image_uri     = var.slack_command_executor.image_uri
#   package_type  = "Image"
#   description   = "Cloud Pratica内でSlackコマンドを実行する Lambda 関数"
#   timeout       = 60 # 1 minute

#   environment {
#     variables = {
#       ENV             = var.env
#       SLACK_BOT_TOKEN = var.slack_command_executor.slack_bot_token
#     }
#   }
# }
