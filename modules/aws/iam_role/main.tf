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
resource "aws_iam_role" "power_user" {
  name = "power-user-${var.env}"
  assume_role_policy = jsonencode(
    {
      "Version" : "2012-10-17",
      "Statement" : [
        {
          "Effect" : "Allow",
          "Principal" : {
            "AWS" : [
              for account_id in local.allowed_power_user_account_ids : "arn:aws:iam::${account_id}:root"
            ]
          },
          "Action" : "sts:AssumeRole",
        }
      ]
  })
}

resource "aws_iam_role_policy_attachment" "power_user" {
  for_each = {
    power_user = "arn:aws:iam::aws:policy/PowerUserAccess"
    read_iam   = aws_iam_policy.iam_read.arn
  }
  role       = aws_iam_role.power_user.name
  policy_arn = each.value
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
Datadog Integration
************************************************************/
data "aws_iam_policy_document" "datadog_aws_integration" {
  statement {
    actions = [
      "apigateway:GET",
      "aoss:BatchGetCollection",
      "aoss:ListCollections",
      "autoscaling:Describe*",
      "backup:List*",
      "bcm-data-exports:GetExport",
      "bcm-data-exports:ListExports",
      "bedrock:GetAgent",
      "bedrock:GetAgentAlias",
      "bedrock:GetFlow",
      "bedrock:GetFlowAlias",
      "bedrock:GetGuardrail",
      "bedrock:GetImportedModel",
      "bedrock:GetInferenceProfile",
      "bedrock:GetMarketplaceModelEndpoint",
      "bedrock:ListAgentAliases",
      "bedrock:ListAgents",
      "bedrock:ListFlowAliases",
      "bedrock:ListFlows",
      "bedrock:ListGuardrails",
      "bedrock:ListImportedModels",
      "bedrock:ListInferenceProfiles",
      "bedrock:ListMarketplaceModelEndpoints",
      "bedrock:ListPromptRouters",
      "bedrock:ListProvisionedModelThroughputs",
      "budgets:ViewBudget",
      "cassandra:Select",
      "cloudfront:GetDistributionConfig",
      "cloudfront:ListDistributions",
      "cloudtrail:DescribeTrails",
      "cloudtrail:GetTrailStatus",
      "cloudtrail:LookupEvents",
      "cloudwatch:Describe*",
      "cloudwatch:Get*",
      "cloudwatch:List*",
      "codeartifact:DescribeDomain",
      "codeartifact:DescribePackageGroup",
      "codeartifact:DescribeRepository",
      "codeartifact:ListDomains",
      "codeartifact:ListPackageGroups",
      "codeartifact:ListPackages",
      "codedeploy:BatchGet*",
      "codedeploy:List*",
      "codepipeline:ListWebhooks",
      "cur:DescribeReportDefinitions",
      "directconnect:Describe*",
      "dynamodb:Describe*",
      "dynamodb:List*",
      "ec2:Describe*",
      "ec2:GetAllowedImagesSettings",
      "ec2:GetEbsDefaultKmsKeyId",
      "ec2:GetInstanceMetadataDefaults",
      "ec2:GetSerialConsoleAccessStatus",
      "ec2:GetSnapshotBlockPublicAccessState",
      "ec2:GetTransitGatewayPrefixListReferences",
      "ec2:SearchTransitGatewayRoutes",
      "ecs:Describe*",
      "ecs:List*",
      "elasticache:Describe*",
      "elasticache:List*",
      "elasticfilesystem:DescribeAccessPoints",
      "elasticfilesystem:DescribeFileSystems",
      "elasticfilesystem:DescribeTags",
      "elasticloadbalancing:Describe*",
      "elasticmapreduce:Describe*",
      "elasticmapreduce:List*",
      "emr-containers:ListManagedEndpoints",
      "emr-containers:ListSecurityConfigurations",
      "emr-containers:ListVirtualClusters",
      "es:DescribeElasticsearchDomains",
      "es:ListDomainNames",
      "es:ListTags",
      "events:CreateEventBus",
      "fsx:DescribeFileSystems",
      "fsx:ListTagsForResource",
      "glacier:GetVaultNotifications",
      "glue:ListRegistries",
      "grafana:DescribeWorkspace",
      "greengrass:GetComponent",
      "greengrass:GetConnectivityInfo",
      "greengrass:GetCoreDevice",
      "greengrass:GetDeployment",
      "health:DescribeAffectedEntities",
      "health:DescribeEventDetails",
      "health:DescribeEvents",
      "kinesis:Describe*",
      "kinesis:List*",
      "lambda:GetPolicy",
      "lambda:List*",
      "lightsail:GetInstancePortStates",
      "logs:DeleteSubscriptionFilter",
      "logs:DescribeLogGroups",
      "logs:DescribeLogStreams",
      "logs:DescribeSubscriptionFilters",
      "logs:FilterLogEvents",
      "logs:PutSubscriptionFilter",
      "logs:TestMetricFilter",
      "macie2:GetAllowList",
      "macie2:GetCustomDataIdentifier",
      "macie2:ListAllowLists",
      "macie2:ListCustomDataIdentifiers",
      "macie2:ListMembers",
      "macie2:GetMacieSession",
      "managedblockchain:GetAccessor",
      "managedblockchain:GetMember",
      "managedblockchain:GetNetwork",
      "managedblockchain:GetNode",
      "managedblockchain:GetProposal",
      "managedblockchain:ListAccessors",
      "managedblockchain:ListInvitations",
      "managedblockchain:ListMembers",
      "managedblockchain:ListNodes",
      "managedblockchain:ListProposals",
      "memorydb:DescribeAcls",
      "memorydb:DescribeMultiRegionClusters",
      "memorydb:DescribeParameterGroups",
      "memorydb:DescribeReservedNodes",
      "memorydb:DescribeSnapshots",
      "memorydb:DescribeSubnetGroups",
      "memorydb:DescribeUsers",
      "oam:ListAttachedLinks",
      "oam:ListSinks",
      "organizations:Describe*",
      "organizations:List*",
      "osis:GetPipeline",
      "osis:GetPipelineBlueprint",
      "osis:ListPipelineBlueprints",
      "osis:ListPipelines",
      "proton:GetComponent",
      "proton:GetDeployment",
      "proton:GetEnvironment",
      "proton:GetEnvironmentAccountConnection",
      "proton:GetEnvironmentTemplate",
      "proton:GetEnvironmentTemplateVersion",
      "proton:GetRepository",
      "proton:GetService",
      "proton:GetServiceInstance",
      "proton:GetServiceTemplate",
      "proton:GetServiceTemplateVersion",
      "proton:ListComponents",
      "proton:ListDeployments",
      "proton:ListEnvironmentAccountConnections",
      "proton:ListEnvironmentTemplateVersions",
      "proton:ListEnvironmentTemplates",
      "proton:ListEnvironments",
      "proton:ListRepositories",
      "proton:ListServiceInstances",
      "proton:ListServiceTemplateVersions",
      "proton:ListServiceTemplates",
      "proton:ListServices",
      "qldb:ListJournalKinesisStreamsForLedger",
      "rds:Describe*",
      "rds:List*",
      "redshift:DescribeClusters",
      "redshift:DescribeLoggingStatus",
      "redshift-serverless:ListEndpointAccess",
      "redshift-serverless:ListManagedWorkgroups",
      "redshift-serverless:ListNamespaces",
      "redshift-serverless:ListRecoveryPoints",
      "redshift-serverless:ListSnapshots",
      "route53:List*",
      "s3:GetBucketLocation",
      "s3:GetBucketLogging",
      "s3:GetBucketNotification",
      "s3:GetBucketTagging",
      "s3:ListAccessGrants",
      "s3:ListAllMyBuckets",
      "s3:PutBucketNotification",
      "s3express:GetBucketPolicy",
      "s3express:GetEncryptionConfiguration",
      "s3express:ListAllMyDirectoryBuckets",
      "s3tables:GetTableBucketMaintenanceConfiguration",
      "s3tables:ListTableBuckets",
      "s3tables:ListTables",
      "savingsplans:DescribeSavingsPlanRates",
      "savingsplans:DescribeSavingsPlans",
      "secretsmanager:GetResourcePolicy",
      "ses:Get*",
      "ses:ListAddonInstances",
      "ses:ListAddonSubscriptions",
      "ses:ListAddressLists",
      "ses:ListArchives",
      "ses:ListContactLists",
      "ses:ListCustomVerificationEmailTemplates",
      "ses:ListMultiRegionEndpoints",
      "ses:ListIngressPoints",
      "ses:ListRelays",
      "ses:ListRuleSets",
      "ses:ListTemplates",
      "ses:ListTrafficPolicies",
      "sns:GetSubscriptionAttributes",
      "sns:List*",
      "sns:Publish",
      "sqs:ListQueues",
      "states:DescribeStateMachine",
      "states:ListStateMachines",
      "support:DescribeTrustedAdvisor*",
      "support:RefreshTrustedAdvisorCheck",
      "tag:GetResources",
      "tag:GetTagKeys",
      "tag:GetTagValues",
      "timestream:DescribeEndpoints",
      "timestream:ListTables",
      "waf-regional:GetRule",
      "waf-regional:GetRuleGroup",
      "waf-regional:ListRuleGroups",
      "waf-regional:ListRules",
      "waf:GetRule",
      "waf:GetRuleGroup",
      "waf:ListRuleGroups",
      "waf:ListRules",
      "wafv2:GetIPSet",
      "wafv2:GetLoggingConfiguration",
      "wafv2:GetRegexPatternSet",
      "wafv2:GetRuleGroup",
      "wafv2:ListLoggingConfigurations",
      "workmail:DescribeOrganization",
      "workmail:ListOrganizations",
      "xray:BatchGetTraces",
      "xray:GetTraceSummaries"
    ]
    resources = ["*"]
  }
}

data "aws_iam_policy_document" "datadog_aws_integration_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::464622532012:root"]
    }
    condition {
      test     = "StringEquals"
      variable = "sts:ExternalId"
      values = [
        "${var.datadog_integration_role_external_id}"
      ]
    }
  }
}

resource "aws_iam_policy" "datadog_aws_integration" {
  name   = "DatadogAWSIntegrationPolicy"
  policy = data.aws_iam_policy_document.datadog_aws_integration.json
}

resource "aws_iam_role" "datadog_aws_integration" {
  name               = "DatadogIntegrationRole"
  description        = "Role for Datadog AWS Integration"
  assume_role_policy = data.aws_iam_policy_document.datadog_aws_integration_assume_role.json
}

resource "aws_iam_role_policy_attachment" "datadog_aws_integration" {
  role       = aws_iam_role.datadog_aws_integration.name
  policy_arn = aws_iam_policy.datadog_aws_integration.arn
}

resource "aws_iam_role_policy_attachment" "datadog_aws_integration_security_audit" {
  role       = aws_iam_role.datadog_aws_integration.name
  policy_arn = "arn:aws:iam::aws:policy/SecurityAudit"
}
