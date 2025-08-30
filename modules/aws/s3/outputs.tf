output "arn_cp_config_bucket" {
  value = module.cp_config.s3_bucket_arn
}

output "domain_name_slack_metrics" {
  value = module.cp_slack_metrics.s3_bucket_bucket_regional_domain_name
}

output "domain_name_kirara" {
  value = module.cp_kirara.s3_bucket_bucket_regional_domain_name
}

output "arn_cp_audit_log_bucket" {
  value = module.audit_log.s3_bucket_arn
}

output "bucket_name_cp_athena_query_result" {
  value = module.athena_query_result.s3_bucket_id
}
