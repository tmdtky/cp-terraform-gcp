// ECSタスク定義はGithub Actionsからデプロイされるため、dataにより最新のタスク定義を取得し、差分が出ないようにする
data "aws_ecs_task_definition" "latest_slack_metrics" {
  task_definition = aws_ecs_task_definition.slack_metrics.family
}

output "arn_slack_metrics" {
  value = data.aws_ecs_task_definition.latest_slack_metrics.arn
}
