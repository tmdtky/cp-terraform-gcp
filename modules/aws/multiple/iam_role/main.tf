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
    cloudwatch      = "arn:aws:iam::aws:policy/CloudWatchLogsFullAccess"
  }
  role       = aws_iam_role.ecs_task_execution.name
  policy_arn = each.value
}

/************************************************************
slack-metrics-backend
************************************************************/
resource "aws_iam_role" "cp_slack_metrics_backend" {
  name = "cp-slack-metrics-backend-${var.env}"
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

resource "aws_iam_role_policy_attachment" "cp_slack_metrics_backend" {
  for_each = {
    cloud_watch = "arn:aws:iam::aws:policy/CloudWatchLogsFullAccess"
    ssm_core    = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  }
  role       = aws_iam_role.cp_slack_metrics_backend.name
  policy_arn = each.value
}

/************************************************************
ECSタスク db-migrator
************************************************************/
resource "aws_iam_role" "cp_db_migrator" {
  name = "cp-db-migrator-${var.env}"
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
resource "aws_iam_role" "cp_ses_configuration_set" {
  name = "cp-ses-configuration-set-${var.env}"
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
            "AWS:SourceArn"     = var.cp_ses_configuration_set_arn
            "AWS:SourceAccount" = var.account_id
          }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "cp_ses_configuration_set" {
  role       = aws_iam_role.cp_ses_configuration_set.name
  policy_arn = aws_iam_policy.cp_ses_configuration_set.arn
}

/************************************************************
Firehose for SES Log
************************************************************/
resource "aws_iam_role" "cp_ses_log_firehose" {
  name = "cp-ses-log-firehose-${var.env}"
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

resource "aws_iam_role_policy_attachment" "cp_ses_log_firehose" {
  role       = aws_iam_role.cp_ses_log_firehose.name
  policy_arn = aws_iam_policy.cp_ses_log_firehose.arn
}

/************************************************************
Github Actions デプロイ用
************************************************************/
resource "aws_iam_role" "cp_github_actions" {
  name               = "cp-github-actions-${var.env}"
  assume_role_policy = data.aws_iam_policy_document.github_actions.json
}

data "aws_iam_policy_document" "github_actions" {
  statement {
    actions = [
      "sts:AssumeRoleWithWebIdentity",
    ]
    principals {
      type = "Federated"
      identifiers = [
        var.oidc_github_actions_arn
      ]
    }
    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values   = local.repository_full_paths
    }
  }
}


resource "aws_iam_role_policy_attachment" "cp_github_actions" {
  for_each = {
    ecr           = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPowerUser"
    ecs           = aws_iam_policy.ecs_write.arn
    lambda = aws_iam_policy.lambda_update.arn
    parameter_store = aws_iam_policy.parameter_store_update.arn
  }
  role       = aws_iam_role.cp_github_actions.name
  policy_arn = each.value
}
