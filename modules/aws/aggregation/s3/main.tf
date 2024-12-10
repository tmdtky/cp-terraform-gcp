module "kirara" {
  source = "terraform-aws-modules/s3-bucket/aws"
  bucket = "cp-kirara-${var.env}"
}