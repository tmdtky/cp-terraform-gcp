output "url_slack_metrics" {
  value = module.ecr_slack_metrics.repository_url
}
output "url_db_migrator" {
  value = module.ecr_db_migrator.repository_url
}
output "url_practice_lambda_calculate" {
  value = module.ecr_practice_lambda_calculate.repository_url
}
output "url_practice_ecs_calculate" {
  value = module.ecr_practice_ecs_calculate.repository_url
}
output "url_media_compressor_invoker" {
  value = module.media_compressor_invoker.repository_url
}
output "url_media_compressor_notify" {
  value = module.media_compressor_notify.repository_url
}
output "url_media_compressor_compress_image" {
  value = module.media_compressor_compress_image.repository_url
}
output "url_media_compressor_compress_video" {
  value = module.media_compressor_compress_video.repository_url
}
output "url_media_compressor_report" {
  value = module.media_compressor_report.repository_url
}
