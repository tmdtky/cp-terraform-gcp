module "kirara" {
  source = "terraform-aws-modules/s3-bucket/aws"
  bucket = "cp-kirara-${var.env}"
}

module "cp_config" {
  source = "terraform-aws-modules/s3-bucket/aws"
  bucket = "cp-config-${var.env}"
  versioning = {
    enabled = true
  }
}

module "cp_ses_log" {
  source = "terraform-aws-modules/s3-bucket/aws"
  bucket = "cp-ses-log-${var.env}"
}
