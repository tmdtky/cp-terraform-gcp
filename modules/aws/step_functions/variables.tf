variable "env" {}
variable "aws_account_id" {}
variable "private_subnet_ids" {
  type = list(string)
}
variable "media_compressor" {
  type = object({
    role_arn                         = string
    compress_video_security_group_id = string
  })
}
