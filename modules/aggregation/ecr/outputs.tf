output "arn_kirara_backend" {
  value = module.ecr_kirara_backend.arn
}

output "arn_db_migrator" {
  value = module.ecr_db_migrator.arn
}

output "arn_slack_metrics" {
  value = module.ecr_slack_metrics.arn
}
