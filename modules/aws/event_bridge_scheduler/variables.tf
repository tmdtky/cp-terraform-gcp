variable "env" {
  type = string
}
variable "iam_role_arn_scheduler_slack_metrics" {
  type = string
}
variable "private_subnet_ids" {
  type = list(string)
}

variable "slack_metrics" {
  type = object({
    ecs_cluster_arn                          = string
    ecs_task_definition_arn_without_revision = string
    security_group_id                        = string
  })
}
