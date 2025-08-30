resource "aws_athena_workgroup" "primary" {
  name          = "primary"
  region        = "ap-northeast-1"
  state         = "ENABLED"
  force_destroy = false
  configuration {
    bytes_scanned_cutoff_per_query     = 10485760 // 10MB
    enforce_workgroup_configuration    = true
    publish_cloudwatch_metrics_enabled = true
    requester_pays_enabled             = false
    engine_version {
      selected_engine_version = "AUTO"
    }
    result_configuration {
      output_location = "s3://${var.primary.s3_bucket_url}/"
    }
  }
}
