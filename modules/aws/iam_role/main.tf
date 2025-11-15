/************************************************************
IAMスイッチロール ReadOnlyAccess
************************************************************/
resource "aws_iam_role" "read_only" {
  name = "read-only-${var.env}"
  assume_role_policy = jsonencode(
    {
      "Version" : "2012-10-17",
      "Statement" : [
        {
          "Effect" : "Allow",
          "Principal" : {
            "AWS" : [
              for account_id in local.allowed_read_only_account_ids : "arn:aws:iam::${account_id}:root"
            ]
          },
          "Action" : "sts:AssumeRole",
        }
      ]
  })
}

resource "aws_iam_role_policy_attachment" "read_only" {
  for_each = {
    read_only = "arn:aws:iam::aws:policy/ReadOnlyAccess"
  }
  role       = aws_iam_role.read_only.name
  policy_arn = each.value
}

/************************************************************
IAMスイッチロール PowerUserAccess
************************************************************/
locals {
  // メンバーが増えるとサイズオーバーになるため、allowed_power_user_account_idsを50個ずつに分割
  power_user_account_ids_chunks = chunklist(local.allowed_power_user_account_ids, 50)
  // チャンクごとにインデックスを付与（0ベース）
  power_user_roles = {
    for idx, chunk in local.power_user_account_ids_chunks : idx => chunk
  }
}

resource "aws_iam_role" "power_user" {
  for_each = local.power_user_roles
  name     = each.key > 0 ? "power-user-${var.env}-${each.key}" : "power-user-${var.env}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          AWS = [
            for account_id in each.value : "arn:aws:iam::${account_id}:root"
          ]
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "power_user" {
  for_each = merge(
    {
      for role_key in keys(aws_iam_role.power_user) : "power-user-${role_key}" => {
        role_key   = role_key
        policy_arn = "arn:aws:iam::aws:policy/PowerUserAccess"
      }
    },
    {
      for role_key in keys(aws_iam_role.power_user) : "read-iam-${role_key}" => {
        role_key   = role_key
        policy_arn = aws_iam_policy.iam_read.arn
      }
    }
  )
  role       = aws_iam_role.power_user[each.value.role_key].name
  policy_arn = each.value.policy_arn
}

/************************************************************
IAMスイッチロール AdministratorAccess
************************************************************/
resource "aws_iam_role" "administrator" {
  name = "administrator-${var.env}"
  assume_role_policy = jsonencode(
    {
      "Version" : "2012-10-17",
      "Statement" : [
        {
          "Effect" : "Allow",
          "Principal" : {
            "AWS" : [
              for account_id in local.allowed_administrator_account_ids : "arn:aws:iam::${account_id}:root"
            ]
          },
          "Action" : "sts:AssumeRole",
        }
      ]
  })
}

resource "aws_iam_role_policy_attachment" "administrator" {
  for_each = {
    administrator = "arn:aws:iam::aws:policy/AdministratorAccess"
  }
  role       = aws_iam_role.administrator.name
  policy_arn = each.value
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

resource "aws_iam_role_policy_attachment" "cp_bastion" {
  for_each = {
    ssm_core = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  }
  role       = aws_iam_role.cp_bastion.name
  policy_arn = each.value
}

resource "aws_iam_instance_profile" "cp_bastion_profile" {
  name = "cp-bastion-${var.env}"
  role = aws_iam_role.cp_bastion.name
}

/************************************************************
EC2 NAT
************************************************************/
resource "aws_iam_role" "cp_nat" {
  name = "cp-nat-${var.env}"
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

resource "aws_iam_role_policy_attachment" "cp_nat" {
  for_each = {
    ssm_core = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  }
  role       = aws_iam_role.cp_nat.name
  policy_arn = each.value
}

resource "aws_iam_instance_profile" "cp_nat_profile" {
  name = "cp-nat-${var.env}"
  role = aws_iam_role.cp_nat.name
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

resource "aws_iam_role_policy_attachment" "ecs_task_execution" {
  for_each = {
    task_execution  = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
    secrets_manager = aws_iam_policy.secrets_manager_read.arn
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
      },
      // Kubernetes応用コースで使用
      local.pod_identity_statement
    ]
  })
}

resource "aws_iam_role_policy_attachment" "cp_slack_metrics_backend" {
  for_each = {
    cloudwatch = "arn:aws:iam::aws:policy/CloudWatchLogsFullAccess"
    ssm_core   = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
    sqs        = aws_iam_policy.sqs_read_write.arn
    ses        = aws_iam_policy.ses_send_email.arn
    s3         = aws_iam_policy.s3_read.arn // MEMO: AWS 応用コースで使用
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
      },
      // Kubernetes応用コースで使用
      local.pod_identity_statement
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
    ecr             = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPowerUser"
    ecs             = "arn:aws:iam::aws:policy/AmazonECS_FullAccess"
    lambda          = aws_iam_policy.lambda_update.arn
    parameter_store = aws_iam_policy.parameter_store_read_write.arn
    secrets_manager = aws_iam_policy.secrets_manager_read.arn
  }
  role       = aws_iam_role.cp_github_actions.name
  policy_arn = each.value
}

/************************************************************
EventBridge Scheduler実行ロール
************************************************************/
resource "aws_iam_role" "cp_scheduler_slack_metrics" {
  name = "cp-scheduler-slack-metrics-${var.env}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "scheduler.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "cp_scheduler_slack_metrics" {
  for_each = {
    ecs_run_task          = aws_iam_policy.ecs_run_task.arn
    pass_role_to_ecs_task = aws_iam_policy.pass_role_to_ecs_task.arn
    // MEMO: AWS 応用コースで使用
    batch  = aws_iam_policy.batch_submit_job.arn
    lambda = aws_iam_policy.lambda_invoke.arn
  }
  role       = aws_iam_role.cp_scheduler_slack_metrics.name
  policy_arn = each.value
}

/************************************************************
Amplify slack-metrics-client
************************************************************/
resource "aws_iam_role" "cp_slack_metrics_client" {
  name = "cp-slack-metrics-client-${var.env}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "amplify.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "cp_slack_metrics_client" {
  for_each = {
    cloudwatch = aws_iam_policy.cloud_watch_logs_write.arn
  }
  role       = aws_iam_role.cp_slack_metrics_client.name
  policy_arn = each.value
}

/************************************************************
Amplify kirara-client
************************************************************/
resource "aws_iam_role" "cp_kirara_client" {
  name = "cp-kirara-client-${var.env}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "amplify.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "cp_kirara_client" {
  for_each = {
    cloudwatch = aws_iam_policy.cloud_watch_logs_write.arn
  }
  role       = aws_iam_role.cp_kirara_client.name
  policy_arn = each.value
}

/************************************************************
EventBridge Scheduler aws-cost-cutter
************************************************************/
resource "aws_iam_role" "cp_scheduler_cost_cutter" {
  name = "cp-scheduler-cost-cutter-${var.env}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "scheduler.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "cp_scheduler_cost_cutter" {
  for_each = {
    rds = aws_iam_policy.rds_start_stop.arn
    ecs = aws_iam_policy.ecs_write.arn
    ec2 = aws_iam_policy.ec2_start_stop.arn
  }
  role       = aws_iam_role.cp_scheduler_cost_cutter.name
  policy_arn = each.value
}

/************************************************************
Kubernetesクラスターロール
************************************************************/
resource "aws_iam_role" "cp_k8s_cluster" {
  name = "cp-k8s-cluster-${var.env}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "eks.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "cp_k8s_cluster" {
  for_each = {
    eks_cluster = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
  }
  role       = aws_iam_role.cp_k8s_cluster.name
  policy_arn = each.value
}

/************************************************************
Kubernetesノードロール
************************************************************/
resource "aws_iam_role" "cp_k8s_node" {
  name = "cp-k8s-node-${var.env}"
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

resource "aws_iam_role_policy_attachment" "cp_k8s_node" {
  for_each = {
    eks_node = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
    eks_cni  = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
    ecr      = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
  }
  role       = aws_iam_role.cp_k8s_node.name
  policy_arn = each.value
}

/************************************************************
Kubernetes External Secrets Operator
************************************************************/
resource "aws_iam_role" "cp_k8s_eso" {
  name = "cp-k8s-eso-${var.env}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      local.pod_identity_statement
    ]
  })
}

resource "aws_iam_role_policy_attachment" "cp_k8s_eso" {
  for_each = {
    secrets_manager = aws_iam_policy.secrets_manager_read.arn
  }
  role       = aws_iam_role.cp_k8s_eso.name
  policy_arn = each.value
}

/************************************************************
EKS ALB Controller
************************************************************/
resource "aws_iam_role" "cp_k8s_alb_controller" {
  name = "cp-k8s-alb-controller-${var.env}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      local.pod_identity_statement
    ]
  })
}

resource "aws_iam_role_policy_attachment" "cp_k8s_alb_controller" {
  role       = aws_iam_role.cp_k8s_alb_controller.name
  policy_arn = aws_iam_policy.cp_k8s_alb_controller.arn
}

/************************************************************
ArgoCD Image Updater
************************************************************/
resource "aws_iam_role" "cp_argocd_image_updater" {
  name = "cp-argocd-image-updater-${var.env}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      local.pod_identity_statement
    ]
  })
}

resource "aws_iam_role_policy_attachment" "cp_argocd_image_updater" {
  for_each = {
    ecr = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
  }
  role       = aws_iam_role.cp_argocd_image_updater.name
  policy_arn = each.value
}

/************************************************************
EKS Log Transfer
************************************************************/
resource "aws_iam_role" "cp_k8s_log_transfer" {
  name = "cp-k8s-log-transfer-${var.env}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      local.pod_identity_statement
    ]
  })
}

resource "aws_iam_role_policy_attachment" "cp_k8s_log_transfer" {
  for_each = {
    cloudwatch = aws_iam_policy.cloud_watch_logs_write.arn
  }
  role       = aws_iam_role.cp_k8s_log_transfer.name
  policy_arn = each.value
}

/************************************************************
EKS EBS CSI Driver
************************************************************/
resource "aws_iam_role" "cp_k8s_ebs_csi_driver" {
  name = "cp-k8s-ebs-csi-driver-${var.env}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      local.pod_identity_statement
    ]
  })
}

resource "aws_iam_role_policy_attachment" "cp_k8s_ebs_csi_driver" {
  for_each = {
    ebs_csi_driver = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
  }
  role       = aws_iam_role.cp_k8s_ebs_csi_driver.name
  policy_arn = each.value
}

/************************************************************
Step Functions practice
************************************************************/
resource "aws_iam_role" "step_functions_practice" {
  name = "step-functions-practice-${var.env}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "states.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "step_functions_practice" {
  for_each = {
    lambda                = "arn:aws:iam::aws:policy/service-role/AWSLambdaRole"
    ecs                   = aws_iam_policy.ecs_write.arn
    pass_role_to_ecs_task = aws_iam_policy.pass_role_to_ecs_task.arn
  }
  role       = aws_iam_role.step_functions_practice.name
  policy_arn = each.value
}

/************************************************************
Step Functions Lambda Calculate
************************************************************/
resource "aws_iam_role" "practice_lambda_calculate" {
  name = "practice-lambda-calculate-${var.env}"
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

resource "aws_iam_role_policy_attachment" "practice_lambda_calculate" {
  for_each = {
    cloudwatch = aws_iam_policy.cloud_watch_logs_write.arn
  }
  role       = aws_iam_role.practice_lambda_calculate.name
  policy_arn = each.value
}

/************************************************************
Step Functions ECS Calculate
************************************************************/
resource "aws_iam_role" "practice_ecs_calculate" {
  name = "practice-ecs-calculate-${var.env}"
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

resource "aws_iam_role_policy_attachment" "practice_ecs_calculate" {
  for_each = {
    // Step FunctionsのCallBackを呼ぶためのポリシー
    step_functions = aws_iam_policy.step_functions_callback.arn
  }
  role       = aws_iam_role.practice_ecs_calculate.name
  policy_arn = each.value
}

/************************************************************
Step Functions media-compressor
************************************************************/
resource "aws_iam_role" "step_functions_media_compressor" {
  name = "step-functions-media-compressor-${var.env}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "states.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "step_functions_media_compressor" {
  for_each = {
    lambda                = "arn:aws:iam::aws:policy/service-role/AWSLambdaRole"
    ecs                   = aws_iam_policy.ecs_write.arn
    pass_role_to_ecs_task = aws_iam_policy.pass_role_to_ecs_task.arn
  }
  role       = aws_iam_role.step_functions_media_compressor.name
  policy_arn = each.value
}

/************************************************************
Lambda media-compressor-compress-image
************************************************************/
resource "aws_iam_role" "media_compressor_compress_image" {
  name = "media-compressor-compress-image-${var.env}"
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

resource "aws_iam_role_policy_attachment" "media_compressor_compress_image" {
  for_each = {
    cloudwatch = aws_iam_policy.cloud_watch_logs_write.arn
    s3         = aws_iam_policy.s3_read_write.arn
  }
  role       = aws_iam_role.media_compressor_compress_image.name
  policy_arn = each.value
}

/************************************************************
Lambda media-compressor-compress-video
************************************************************/
resource "aws_iam_role" "media_compressor_compress_video" {
  name = "media-compressor-compress-video-${var.env}"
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

resource "aws_iam_role_policy_attachment" "media_compressor_compress_video" {
  for_each = {
    cloudwatch     = aws_iam_policy.cloud_watch_logs_write.arn
    s3             = aws_iam_policy.s3_read_write.arn
    step_functions = aws_iam_policy.step_functions_callback.arn
  }
  role       = aws_iam_role.media_compressor_compress_video.name
  policy_arn = each.value
}

/************************************************************
Lambda media-compressor-notify-result
************************************************************/
resource "aws_iam_role" "media_compressor_notify_result" {
  name = "media-compressor-notify-result-${var.env}"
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

resource "aws_iam_role_policy_attachment" "media_compressor_notify_result" {
  for_each = {
    cloudwatch = aws_iam_policy.cloud_watch_logs_write.arn
  }
  role       = aws_iam_role.media_compressor_notify_result.name
  policy_arn = each.value
}

/************************************************************
Lambda media-compressor-invoker
************************************************************/
resource "aws_iam_role" "media_compressor_invoker" {
  name = "media-compressor-invoker-${var.env}"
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

resource "aws_iam_role_policy_attachment" "media_compressor_invoker" {
  for_each = {
    s3             = aws_iam_policy.s3_read.arn
    step_functions = aws_iam_policy.start_step_functions.arn
    cloudwatch     = aws_iam_policy.cloud_watch_logs_write.arn
  }
  role       = aws_iam_role.media_compressor_invoker.name
  policy_arn = each.value
}

/************************************************************
slack-metrics-lambda
************************************************************/
resource "aws_iam_role" "slack_metrics_lambda" {
  name = "cp-slack-metrics-lambda-${var.env}"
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

resource "aws_iam_role_policy_attachment" "slack_metrics_lambda" {
  for_each = {
    cloudwatch      = aws_iam_policy.cloud_watch_logs_write.arn
    parameter_store = aws_iam_policy.parameter_store_read.arn
    sqs             = aws_iam_policy.sqs_read_write.arn
    eni             = "arn:aws:iam::aws:policy/service-role/AWSLambdaENIManagementAccess"
    rds             = aws_iam_policy.db_connect.arn
  }
  role       = aws_iam_role.slack_metrics_lambda.name
  policy_arn = each.value
}

/************************************************************
RDS proxy
************************************************************/
resource "aws_iam_role" "cp_rds_proxy" {
  name = "cp-rds-proxy-${var.env}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "rds.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "cp_rds_proxy" {
  for_each = {
    secrets_manager = aws_iam_policy.secrets_manager_read.arn
  }
  role       = aws_iam_role.cp_rds_proxy.name
  policy_arn = each.value
}

/************************************************************
Kinesis Firehose audit-log
************************************************************/
resource "aws_iam_role" "firehose_audit_log" {
  name = "firehose-audit-log-${var.env}"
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

resource "aws_iam_role_policy_attachment" "firehose_audit_log" {
  for_each = {
    s3     = aws_iam_policy.s3_write.arn
    lambda = aws_iam_policy.lambda_invoke.arn
    glue   = aws_iam_policy.glue_table_read.arn
  }
  role       = aws_iam_role.firehose_audit_log.name
  policy_arn = each.value
}

/************************************************************
CloudWatch Logs slack-metrics-audit-log
************************************************************/
resource "aws_iam_role" "logs_lambda_slack_metrics_api" {
  name = "logs-lambda-slack-metrics-api-${var.env}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "logs.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "logs_lambda_slack_metrics_api" {
  for_each = {
    firehose = aws_iam_policy.firehose_write.arn
  }
  role       = aws_iam_role.logs_lambda_slack_metrics_api.name
  policy_arn = each.value
}

/************************************************************
Lambda firehose-cwlogs-transformer
************************************************************/
resource "aws_iam_role" "firehose_cwlogs_transformer" {
  name = "firehose-cwlogs-transformer-${var.env}"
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

resource "aws_iam_role_policy_attachment" "firehose_cwlogs_transformer" {
  for_each = {
    cloudwatch = aws_iam_policy.cloud_watch_logs_write.arn
  }
  role       = aws_iam_role.firehose_cwlogs_transformer.name
  policy_arn = each.value
}

/************************************************************
Glue Crawler audit-log
************************************************************/
resource "aws_iam_role" "glue_crawler_audit_log" {
  name = "glue-crawler-audit-log-${var.env}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "glue.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "glue_crawler_audit_log" {
  for_each = {
    glue = "arn:aws:iam::aws:policy/service-role/AWSGlueServiceRole"
    s3   = aws_iam_policy.s3_read.arn
  }
  role       = aws_iam_role.glue_crawler_audit_log.name
  policy_arn = each.value
}

/************************************************************
Amazon Q でSlack連携をする際のチャンネルロール
************************************************************/
resource "aws_iam_role" "amazon_q_slack" {
  name = "amazon-q-slack-${var.env}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "q.amazonaws.com"
        }
      }
    ]
  })
}

/************************************************************
Datadog AWS Integration
************************************************************/
data "aws_iam_policy_document" "datadog_aws_integration_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type = "AWS"
      # Datadog社のAWSアカウントID(JP)
      identifiers = ["arn:aws:iam::417141415827:root"]
    }
    dynamic "condition" {
      for_each = var.datadog_aws_integration_external_id != null ? [1] : []
      content {
        test     = "StringEquals"
        variable = "sts:ExternalId"
        values = [
          var.datadog_aws_integration_external_id
        ]
      }
    }
  }
}

resource "aws_iam_role" "datadog_aws_integration" {
  name               = "DatadogIntegrationRole"
  description        = "Role for Datadog AWS Integration"
  assume_role_policy = data.aws_iam_policy_document.datadog_aws_integration_assume_role.json
}

resource "aws_iam_role_policy_attachment" "datadog_aws_integration" {
  // MEMO: セキュリティを高めるため、external_idがnullの場合はポリシーの紐付けを解除（ロールは作成される）
  for_each = var.datadog_aws_integration_external_id != null ? {
    custom         = aws_iam_policy.datadog_aws_integration.arn
    security_audit = "arn:aws:iam::aws:policy/SecurityAudit"
  } : {}
  role       = aws_iam_role.datadog_aws_integration.name
  policy_arn = each.value
}

/************************************************************
Datadogコースで使用する cost-api用のロール
************************************************************/
resource "aws_iam_role" "cost_api" {
  name = "cost-api-${var.env}"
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

resource "aws_iam_role_policy_attachment" "cost_api" {
  for_each = {
    cost_and_usage = aws_iam_policy.read_cost_and_usage.arn
  }
  role       = aws_iam_role.cost_api.name
  policy_arn = each.value
}
