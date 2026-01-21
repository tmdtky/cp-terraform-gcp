output "email_slack_metrics_backend" {
  value = module.slack_metrics_backend.email
}
output "email_db_migrator" {
  value = module.db_migrator.email
}
output "email_scheduler_slack_metrics" {
  value = module.scheduler_slack_metrics.email
}
output "email_scheduler_cost_cutter" {
  value = module.scheduler_cost_cutter.email
}
output "email_cloud_tasks" {
  value = module.cloud_tasks.email
}
output "email_bastion" {
  value = module.bastion.email
}
output "email_cloud_build" {
  value = module.cloud_build.email
}
