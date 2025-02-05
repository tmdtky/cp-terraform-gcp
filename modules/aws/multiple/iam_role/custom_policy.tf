/************************************************************
Secrets Manager Readonly
************************************************************/
resource "aws_iam_policy" "secrets_manager_readonly" {
  name = "secrets-manager-readonly-${var.env}"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

/************************************************************
SES Configuration Set
************************************************************/
resource "aws_iam_policy" "cp_ses_configuration_set" {
  name = "cp-ses-configuration-set-${var.env}"
  policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Sid" : "0",
        "Effect" : "Allow",
        "Action" : "firehose:ListDeliveryStreams",
        "Resource" : "*"
      },
      {
        "Sid" : "1",
        "Effect" : "Allow",
        "Action" : "firehose:*",
        "Resource" : "arn:aws:firehose:*:${var.account_id}:deliverystream/cp-ses-log-${var.env}"
      }
    ]
  })
}

/************************************************************
Firehose for SES Log
************************************************************/
resource "aws_iam_policy" "cp_ses_log_firehose" {
  name = "cp-ses-log-firehose-${var.env}"
  path = "/service-role/"
  policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Sid" : "",
        "Effect" : "Allow",
        "Action" : [
          "glue:GetTable",
          "glue:GetTableVersion",
          "glue:GetTableVersions"
        ],
        "Resource" : [
          "arn:aws:glue:${var.region}:${var.account_id}:catalog",
          "arn:aws:glue:${var.region}:${var.account_id}:database/%FIREHOSE_POLICY_TEMPLATE_PLACEHOLDER%",
          "arn:aws:glue:${var.region}:${var.account_id}:table/%FIREHOSE_POLICY_TEMPLATE_PLACEHOLDER%/%FIREHOSE_POLICY_TEMPLATE_PLACEHOLDER%"
        ]
      },
      {
        "Sid" : "",
        "Effect" : "Allow",
        "Action" : [
          "kafka:GetBootstrapBrokers",
          "kafka:DescribeCluster",
          "kafka:DescribeClusterV2",
          "kafka-cluster:Connect"
        ],
        "Resource" : "arn:aws:kafka:${var.region}:${var.account_id}:cluster/%FIREHOSE_POLICY_TEMPLATE_PLACEHOLDER%/%FIREHOSE_POLICY_TEMPLATE_PLACEHOLDER%"
      },
      {
        "Sid" : "",
        "Effect" : "Allow",
        "Action" : [
          "kafka-cluster:DescribeTopic",
          "kafka-cluster:DescribeTopicDynamicConfiguration",
          "kafka-cluster:ReadData"
        ],
        "Resource" : "arn:aws:kafka:${var.region}:${var.account_id}:topic/%FIREHOSE_POLICY_TEMPLATE_PLACEHOLDER%/%FIREHOSE_POLICY_TEMPLATE_PLACEHOLDER%/%FIREHOSE_POLICY_TEMPLATE_PLACEHOLDER%"
      },
      {
        "Sid" : "",
        "Effect" : "Allow",
        "Action" : [
          "kafka-cluster:DescribeGroup"
        ],
        "Resource" : "arn:aws:kafka:${var.region}:${var.account_id}:group/%FIREHOSE_POLICY_TEMPLATE_PLACEHOLDER%/%FIREHOSE_POLICY_TEMPLATE_PLACEHOLDER%/*"
      },
      {
        "Sid" : "",
        "Effect" : "Allow",
        "Action" : [
          "s3:AbortMultipartUpload",
          "s3:GetBucketLocation",
          "s3:GetObject",
          "s3:ListBucket",
          "s3:ListBucketMultipartUploads",
          "s3:PutObject"
        ],
        "Resource" : [
          "arn:aws:s3:::cp-ses-log-stg",
          "arn:aws:s3:::cp-ses-log-stg/*"
        ]
      },
      {
        "Sid" : "",
        "Effect" : "Allow",
        "Action" : [
          "lambda:InvokeFunction",
          "lambda:GetFunctionConfiguration"
        ],
        "Resource" : "arn:aws:lambda:${var.region}:${var.account_id}:function:%FIREHOSE_POLICY_TEMPLATE_PLACEHOLDER%"
      },
      {
        "Effect" : "Allow",
        "Action" : [
          "kms:GenerateDataKey",
          "kms:Decrypt"
        ],
        "Resource" : [
          "arn:aws:kms:${var.region}:${var.account_id}:key/%FIREHOSE_POLICY_TEMPLATE_PLACEHOLDER%"
        ],
        "Condition" : {
          "StringEquals" : {
            "kms:ViaService" : "s3.${var.region}.amazonaws.com"
          },
          "StringLike" : {
            "kms:EncryptionContext:aws:s3:arn" : [
              "arn:aws:s3:::%FIREHOSE_POLICY_TEMPLATE_PLACEHOLDER%/*",
              "arn:aws:s3:::%FIREHOSE_POLICY_TEMPLATE_PLACEHOLDER%"
            ]
          }
        }
      },
      {
        "Sid" : "",
        "Effect" : "Allow",
        "Action" : [
          "logs:PutLogEvents"
        ],
        "Resource" : [
          "arn:aws:logs:${var.region}:${var.account_id}:log-group:/aws/kinesisfirehose/cp-ses-log-stg:log-stream:*",
          "arn:aws:logs:${var.region}:${var.account_id}:log-group:%FIREHOSE_POLICY_TEMPLATE_PLACEHOLDER%:log-stream:*"
        ]
      },
      {
        "Sid" : "",
        "Effect" : "Allow",
        "Action" : [
          "kinesis:DescribeStream",
          "kinesis:GetShardIterator",
          "kinesis:GetRecords",
          "kinesis:ListShards"
        ],
        "Resource" : "arn:aws:kinesis:${var.region}:${var.account_id}:stream/%FIREHOSE_POLICY_TEMPLATE_PLACEHOLDER%"
      },
      {
        "Effect" : "Allow",
        "Action" : [
          "kms:Decrypt"
        ],
        "Resource" : [
          "arn:aws:kms:${var.region}:${var.account_id}:key/%FIREHOSE_POLICY_TEMPLATE_PLACEHOLDER%"
        ],
        "Condition" : {
          "StringEquals" : {
            "kms:ViaService" : "kinesis.${var.region}.amazonaws.com"
          },
          "StringLike" : {
            "kms:EncryptionContext:aws:kinesis:arn" : "arn:aws:kinesis:${var.region}:${var.account_id}:stream/%FIREHOSE_POLICY_TEMPLATE_PLACEHOLDER%"
          }
        }
      }
    ]
  })
}

/************************************************************
ECS Write
************************************************************/
resource "aws_iam_policy" "ecs_write" {
  name = "ecs-write-${var.env}"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ecs:UpdateService",
          "ecs:RunTask"
        ]
        Resource = "*"
      }
    ]
  })
}

/************************************************************
Lambda Update
************************************************************/
resource "aws_iam_policy" "lambda_update" {
  name = "lambda-update-${var.env}"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "lambda:UpdateFunctionCode",
          "lambda:UpdateFunctionConfiguration"
        ]
        Resource = "*"
      }
    ]
  })
}

/************************************************************
Parameter Store Update
************************************************************/
resource "aws_iam_policy" "parameter_store_update" {
  name = "parameter-store-update-${var.env}"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "ssm:PutParameter"
        Resource = "*"
      }
    ]
  })
}


/************************************************************
IAM Read Policy
************************************************************/
resource "aws_iam_policy" "iam_read_policy" {
  name = "iam-read-policy-${var.env}"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "iam:GetUser",
          "iam:ListUsers",
          "iam:GetRole",
          "iam:ListRoles",
          "iam:GetPolicy",
          "iam:ListPolicies",
          "iam:GetPolicyVersion",
          "iam:ListPolicyVersions",
          "iam:ListRolePolicies",
          "iam:GetRolePolicy",
          "iam:ListAttachedRolePolicies",
          "iam:GetUserPolicy",
          "iam:ListUserPolicies",
          "iam:ListAttachedUserPolicies",
          "iam:GetAccountAuthorizationDetails"
        ]
        Resource = "*"
      }
    ]
  })
}
