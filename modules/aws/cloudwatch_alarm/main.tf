resource "aws_cloudwatch_metric_alarm" "server_error_slack_metrics_api" {
  namespace           = "stg/slack-metrics/api"
  metric_name         = "500ErrorCount"
  statistic           = "Sum"
  period              = 60                              // 1分間
  comparison_operator = "GreaterThanOrEqualToThreshold" // 以上
  threshold           = local.server_error_slack_metrics_api.threshold
  evaluation_periods  = 1              // 評価期間 (分)
  datapoints_to_alarm = 1              // アラームを実行するデータポイント
  treat_missing_data  = "notBreaching" // 欠落データを適正として処理
  alarm_actions       = [var.sns_topic_arn_ntf_alarm]
  alarm_name          = "500-error-slack-metrics-api-${var.env}"
  alarm_description   = <<-EOT
		【りょうま】
		Slack Metrics APIで1分間に${local.server_error_slack_metrics_api.threshold}回以上のサーバエラーが発生しました。
		直ちに以下のロググループを確認してください！

		```
		/aws/lambda/slack-metrics-api-${var.env}
		```
	EOT
  region              = "ap-northeast-1"
}

resource "aws_cloudwatch_metric_alarm" "rds_cpu_cloud_pratica" {
  namespace           = "AWS/RDS"
  metric_name         = "CPUUtilization"
  statistic           = "Maximum"
  period              = 60                              // 1分間
  comparison_operator = "GreaterThanOrEqualToThreshold" // 以上
  threshold           = local.rds_cpu_cloud_pratica.threshold
  evaluation_periods  = 1              // 評価期間 (分)
  datapoints_to_alarm = 1              // アラームを実行するデータポイント
  treat_missing_data  = "notBreaching" // 欠落データを適正として処理
  alarm_actions       = [var.sns_topic_arn_ntf_alarm]
  alarm_name          = "rds-cpu-cloud-pratica-${var.env}"
  alarm_description   = <<-EOT
		【りょうま】
		RDS cloud-pratica-stg インスタンスのCPU使用率が閾値の${local.rds_cpu_cloud_pratica.threshold}%を超えました。
		直ちにスペックの調整を行ってください。
	EOT
}
