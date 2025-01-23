output "kirara" {
  value = module.kirara
}

output "arn_cp_config_bucket" {
  value = module.cp_config.s3_bucket_arn
}
