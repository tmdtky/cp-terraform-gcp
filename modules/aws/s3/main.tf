module "cp_config" {
  source = "terraform-aws-modules/s3-bucket/aws"
  bucket = "cp-config-${var.env}"
  versioning = {
    enabled = true
  }
  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "aws:kms"
      }
      bucket_key_enabled = true
    }
  }
  lifecycle_rule = [
    {
      id      = "delete-noncurrent-version"
      enabled = true
      noncurrent_version_expiration = {
        days = 30
      }
    }
  ]
}
