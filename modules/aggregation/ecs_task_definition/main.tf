variable "secrets_manager_arn_db_main" {}
variable "ecs_task_execution_role_arn" {}

variable "ecr_arn_slack_metrics" {}
variable "ecs_task_spec_slack_metrics" {
	type = object({
		cpu = number
		memory = number
	})
}

variable "ecs_task_role_arn_slack_metrics_backend" {}

module "slack_metrics_backend" {
  source             = "../../aws/ecs_task_definition"
  family             = "slack-metrics-${var.env}"
  cpu                = var.ecs_task_spec_slack_metrics.cpu
  memory             = var.ecs_task_spec_slack_metrics.memory
  execution_role_arn = var.ecs_task_execution_role_arn
  task_role_arn      = var.ecs_task_role_arn_slack_metrics_backend
  container_definitions = [
    {
      name      = "app"
      image     = "${var.ecr_arn_slack_metrics}:latest"
      essential = true
      port_mappings = [
        {
          host_port      = 80
          container_port = 8080
        }
      ]
      secrets = [
        {
          name      = "POSTGRES_MAIN_HOST"
          valueFrom = "${var.secrets_manager_arn_db_main}:host::"
        },
        {
          name      = "POSTGRES_MAIN_USER"
          valueFrom = "${var.secrets_manager_arn_db_main}:user::"
        },
        {
          name      = "POSTGRES_MAIN_PASSWORD"
          valueFrom = "${var.secrets_manager_arn_db_main}:password::"
        },
      ]
      log_configuration = {
        log_driver = "awslogs"
        options = {
          awslogs-create-log-group = true
          awslogs-group            = "/ecs/slack-metrics-backend-${var.env}"
          awslogs-stream-prefix    = "ecs"
          awslogs-region           = "ap-southeast-1"
        }
      }
    }
  ]
}