// ECSタスク定義はGithub Actionsからデプロイされるため、dataにより最新のタスク定義を取得し、差分が出ないようにする
data "aws_ecs_task_definition" "latest_slack_metrics_api" {
  task_definition = aws_ecs_task_definition.slack_metrics_api.family
}

data "aws_ecs_task_definition" "latest_slack_metrics_batch" {
  task_definition = aws_ecs_task_definition.slack_metrics_batch.family
}


output "arn_slack_metrics_api" {
  value = data.aws_ecs_task_definition.latest_slack_metrics_api.arn
}

output "arn_without_revision_slack_metrics_batch" {
  value = data.aws_ecs_task_definition.latest_slack_metrics_batch.arn_without_revision
}
