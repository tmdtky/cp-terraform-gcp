output "arn_kirara_backend" {
  value = module.ecr_kirara_backend.arn
}

output "arn_db_migrator" {
  value = module.ecr_db_migrator.arn
}
