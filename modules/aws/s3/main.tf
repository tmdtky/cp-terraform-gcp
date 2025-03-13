module "cp_config" {
  source = "terraform-aws-modules/s3-bucket/aws"
  bucket = "cp-config-${var.env}"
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
  source = "terraform-aws-modules/s3-bucket/aws"
  bucket = "cp-slack-metrics-${var.env}"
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
