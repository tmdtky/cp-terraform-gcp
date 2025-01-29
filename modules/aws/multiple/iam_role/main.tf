/************************************************************
IAMスイッチロール ReadOnlyAccess
************************************************************/
resource "aws_iam_role" "read_only" {
  count = var.allowed_read_only_account_ids != [] ? 1 : 0
  name  = "read-only-${var.env}"
  assume_role_policy = jsonencode(
    {
      "Version" : "2012-10-17",
      "Statement" : [
        {
          "Effect" : "Allow",
          "Principal" : {
            "AWS" : [
              for account_id in var.allowed_read_only_account_ids : "arn:aws:iam::${account_id}:root"
            ]
          },
          "Action" : "sts:AssumeRole",
        }
      ]
  })
}

resource "aws_iam_role_policy_attachment" "read_only" {
  count      = var.allowed_read_only_account_ids != [] ? 1 : 0
  role       = aws_iam_role.read_only[0].name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

/************************************************************
IAMスイッチロール PowerUserAccess
************************************************************/
resource "aws_iam_role" "power_user" {
  count = var.allowed_power_user_account_ids != [] ? 1 : 0
  name  = "power-user-${var.env}"
  assume_role_policy = jsonencode(
    {
      "Version" : "2012-10-17",
      "Statement" : [
        {
          "Effect" : "Allow",
          "Principal" : {
            "AWS" : [
              for account_id in var.allowed_power_user_account_ids : "arn:aws:iam::${account_id}:root"
            ]
          },
          "Action" : "sts:AssumeRole",
        }
      ]
  })
}

resource "aws_iam_role_policy_attachment" "power_user" {
  count      = var.allowed_power_user_account_ids != [] ? 1 : 0
  role       = aws_iam_role.power_user[0].name
  policy_arn = "arn:aws:iam::aws:policy/PowerUserAccess"
}
/************************************************************
IAMスイッチロール AdministratorAccess
************************************************************/
resource "aws_iam_role" "administrator" {
  count = var.allowed_administrator_account_ids != [] ? 1 : 0
  name  = "administrator-${var.env}"
  assume_role_policy = jsonencode(
    {
      "Version" : "2012-10-17",
      "Statement" : [
        {
          "Effect" : "Allow",
          "Principal" : {
            "AWS" : [
              for account_id in var.allowed_administrator_account_ids : "arn:aws:iam::${account_id}:root"
            ]
          },
          "Action" : "sts:AssumeRole",
        }
      ]
  })
}

resource "aws_iam_role_policy_attachment" "administrator" {
  count      = var.allowed_administrator_account_ids != [] ? 1 : 0
  role       = aws_iam_role.administrator[0].name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

/************************************************************
EC2 bastion
************************************************************/
resource "aws_iam_role" "cp_bastion" {
  name = "cp-bastion-${var.env}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "cp_bastion_policy" {
  role       = aws_iam_role.cp_bastion.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "cp_bastion_profile" {
  name = "cp-bastion-${var.env}"
  role = aws_iam_role.cp_bastion.name
}

/************************************************************
ECS Task Execution Role
************************************************************/
resource "aws_iam_role" "ecs_task_execution" {
  name = "ecs-task-execution-${var.env}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_task_execution_s3" {
  for_each = {
    task_execution  = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
    secrets_manager = aws_iam_policy.secrets_manager_readonly.arn
    s3              = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
  }
  role       = aws_iam_role.ecs_task_execution.name
  policy_arn = each.value
}

/************************************************************
slack-metrics-backend
************************************************************/
resource "aws_iam_role" "slack_metrics_backend" {
  name = "slack-metrics-backend-${var.env}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "slack_metrics_backend" {
  for_each = {
    cloud_watch = "arn:aws:iam::aws:policy/CloudWatchLogsFullAccess"
    ssm_core    = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  }
  role       = aws_iam_role.slack_metrics_backend.name
  policy_arn = each.value
}

/************************************************************
Lambda slack-command-executor
************************************************************/
resource "aws_iam_role" "cp_slack_command_executor" {
  name = "cp-slack-command-executor-${var.env}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

/************************************************************
SES Configuration Set
************************************************************/
resource "aws_iam_role" "ses_configuration_set" {
  name = "SES_Configuration_Sets"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ses.amazonaws.com"
        }
        Condition = {
          StringEquals = {
            "AWS:SourceArn"     = "arn:aws:ses:${var.region}:${var.account_id}:configuration-set/cp-ses-configuration-set-${var.env}"
            "AWS:SourceAccount" = var.account_id
          }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ses_configuration_set" {
  role       = aws_iam_role.ses_configuration_set.name
  policy_arn = aws_iam_policy.ses_configuration_set.arn
}

/************************************************************
Firehose for SES Log
************************************************************/
resource "aws_iam_role" "ses_log_firehose" {
  name = "KinesisFirehoseServiceRole-PUT-S3-B-ap-northeast-1-1737038295355"
  path = "/service-role/"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "firehose.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ses_log_firehose" {
  for_each = {
    ses_log  = aws_iam_policy.ses_log.arn
    firehose = aws_iam_policy.firehose.arn
  }
  role       = aws_iam_role.ses_log_firehose.name
  policy_arn = each.value
}
