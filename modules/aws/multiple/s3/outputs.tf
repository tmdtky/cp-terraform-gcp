output "kirara" {
  value = module.kirara
}

output "arn_cp_config_bucket" {
  value = module.cp_config.s3_bucket_arn
}

output "arn_ses_log_bucket" {
  value = module.ses_log.s3_bucket_arn
}
