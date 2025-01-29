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
resource "aws_iam_policy" "ses_configuration_set" {
  name = "SES_Configuration_Sets"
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
resource "aws_iam_policy" "ses_log" {
  name = "KinesisFirehoseServicePolicy-cp-ses-log-stg-ap-northeast-1"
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

resource "aws_iam_policy" "firehose" {
  name = "KinesisFirehoseServicePolicy-PUT-S3-BMUfQ-${var.region}"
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
            "kms:ViaService" : "s3.ap-northeast-1.amazonaws.com"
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
          "arn:aws:logs:${var.region}:${var.account_id}:log-group:/aws/kinesisfirehose/PUT-S3-BMUfQ:log-stream:*",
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
            "kms:ViaService" : "kinesis.ap-northeast-1.amazonaws.com"
          },
          "StringLike" : {
            "kms:EncryptionContext:aws:kinesis:arn" : "arn:aws:kinesis:${var.region}:${var.account_id}:stream/%FIREHOSE_POLICY_TEMPLATE_PLACEHOLDER%"
          }
        }
      }
    ]
  })
}
