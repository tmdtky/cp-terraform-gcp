module "bizibl_recording_output" {
  source = "terraform-aws-modules/s3-bucket/aws"
  bucket = "cp-kirara-contents-${var.env}"
}