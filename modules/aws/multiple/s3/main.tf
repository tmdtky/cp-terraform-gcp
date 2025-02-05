module "kirara" {
  source = "terraform-aws-modules/s3-bucket/aws"
  bucket = "cp-kirara-${var.env}"
  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "aws:kms"
      }
      bucket_key_enabled = true
    }
  }
}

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
}

module "cp_ses_log" {
  source = "terraform-aws-modules/s3-bucket/aws"
  bucket = "cp-ses-log-${var.env}"
  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "aws:kms"
      }
      bucket_key_enabled = true
    }
  }
}
