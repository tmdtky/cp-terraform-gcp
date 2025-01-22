/************************************************************
Common
************************************************************/
variable "env" {}
variable "secrets_manager_arn_db_host_main_instance" {}
variable "ecs_task_execution_role_arn" {}
variable "ecs_task_specs" {
  type = object({
    slack_metrics = object({
      cpu    = number
      memory = number
    })
  })
}

/************************************************************
Secrets Manager for DB users
************************************************************/
variable "secrets_manager_arn_db_user_operator" {}
variable "secrets_manager_arn_db_user_slack_metrics" {}

/************************************************************
ECR (imageタグを含むURL)
************************************************************/
variable "ecr_url_slack_metrics" {}

/************************************************************
ECS Task Role
************************************************************/
variable "ecs_task_role_arn_slack_metrics" {}
