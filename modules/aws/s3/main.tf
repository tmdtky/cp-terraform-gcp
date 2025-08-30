module "cp_config" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.7.0"
  bucket  = "cp-config-${var.env}"
  versioning = {
    enabled = true
  }
  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
      bucket_key_enabled = true
    }
  }
}

module "cp_slack_metrics" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.7.0"
  bucket  = "cp-slack-metrics-${var.env}"
  versioning = {
    enabled = true
  }
  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
      bucket_key_enabled = true
    }
  }

  lifecycle_rule = [
    {
      id      = "noncurrent-version-expiration"
      enabled = true
      noncurrent_version_expiration = {
        days = 90
      }
      filter = {
        prefix = ""
      }
    }
  ]
}

resource "aws_s3_bucket_policy" "slack_metrics" {
  count  = var.slack_metrics.cloudfront_distribution_arn != null ? 1 : 0
  bucket = module.cp_slack_metrics.s3_bucket_id
  policy = jsonencode({
    Version = "2008-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action   = "s3:GetObject"
        Resource = "arn:aws:s3:::${module.cp_slack_metrics.s3_bucket_id}/*"
        Condition = {
          StringEquals = {
            "AWS:SourceArn" : var.slack_metrics.cloudfront_distribution_arn
          }
        }
      }
    ]
  })
}

module "cp_kirara" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.7.0"
  bucket  = "cp-kirara-${var.env}"
  versioning = {
    enabled = true
  }
  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
      bucket_key_enabled = true
    }
  }
}

resource "aws_s3_bucket_policy" "kirara" {
  count  = var.kirara.cloudfront_distribution_arn != null ? 1 : 0
  bucket = module.cp_kirara.s3_bucket_id
  policy = jsonencode({
    Version = "2008-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action   = "s3:GetObject"
        Resource = "arn:aws:s3:::${module.cp_kirara.s3_bucket_id}/*"
        Condition = {
          StringEquals = {
            "AWS:SourceArn" : var.kirara.cloudfront_distribution_arn
          }
        }
      }
    ]
  })
}

module "media_compressor" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.7.0"
  bucket  = "cp-media-compressor-${var.env}"
  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
      bucket_key_enabled = true
    }
  }
}

module "audit_log" {
  source = "terraform-aws-modules/s3-bucket/aws"
  bucket = "cp-audit-log-${var.env}"
  versioning = {
    enabled = true
  }
  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
      bucket_key_enabled = true
    }
  }
}

module "athena_query_result" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.7.0"
  bucket  = "cp-athena-query-result-${var.env}"
  versioning = {
    enabled = true
  }
  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
      bucket_key_enabled = true
    }
  }
  lifecycle_rule = [
    {
      id      = "current-version-expiration"
      enabled = true
      expiration = {
        days = 30
      }
    },
    {
      id      = "noncurrent-version-expiration"
      enabled = true
      noncurrent_version_expiration = {
        days = 7
      }
    }
  ]
}
