resource "aws_kinesis_firehose_delivery_stream" "slack_metrics_audit_log" {
  name           = "slack-metrics-audit-log-${var.env}"
  region         = "ap-northeast-1"
  destination    = "extended_s3"
  destination_id = "destinationId-000000000001"

  extended_s3_configuration {
    bucket_arn          = var.slack_metrics_audit_log.destination_bucket_arn
    buffering_interval  = 10
    buffering_size      = 5
    compression_format  = "UNCOMPRESSED"
    custom_time_zone    = "Asia/Tokyo"
    error_output_prefix = "error/"
    file_extension      = ".json.gz"
    prefix              = "json/slack_metrics/!{timestamp:'year='yyyy'/month='MM'/day='dd'/hour='HH}/"
    role_arn            = var.slack_metrics_audit_log.role_arn
    s3_backup_mode      = "Disabled"
    cloudwatch_logging_options {
      enabled         = true
      log_group_name  = "/aws/kinesisfirehose/slack-metrics-audit-log-${var.env}"
      log_stream_name = "DestinationDelivery"
    }
    processing_configuration {
      enabled = true
      processors {
        type = "Lambda"
        parameters {
          parameter_name  = "BufferIntervalInSeconds"
          parameter_value = "10"
        }
        parameters {
          parameter_name  = "LambdaArn"
          parameter_value = "${var.slack_metrics_audit_log.record_transformer_lambda_arn}:$LATEST"
        }
      }
    }
  }
  server_side_encryption {
    enabled  = false
    key_arn  = null
    key_type = "AWS_OWNED_CMK"
  }
}
