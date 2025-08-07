/************************************************************
practice-lambda-calculate
************************************************************/
resource "aws_lambda_function" "practice_lambda_calculate" {
  function_name = "practice-lambda-calculate-${var.env}"
  role          = var.practice_lambda_calculate.role_arn
  image_uri     = var.practice_lambda_calculate.image_uri
  package_type  = "Image"
  description   = "Step Functions practice-lambda の Calculate を実行する Lambda 関数"
  timeout       = 60 # 1 minute
}

/************************************************************
media-compressor-compress-image
************************************************************/
resource "aws_lambda_function" "media_compressor_compress_image" {
  function_name = "media-compressor-compress-image-${var.env}"
  role          = var.media_compressor_compress_image.role_arn
  image_uri     = var.media_compressor_compress_image.image_uri
  package_type  = "Image"
  description   = "media-compressor の CompressImage を実行する Lambda 関数"
  memory_size   = 512
  timeout       = 300 # 5 minutes
}

/************************************************************
media-compressor-notify-result
************************************************************/
resource "aws_lambda_function" "media_compressor_notify_result" {
  function_name = "media-compressor-notify-result-${var.env}"
  role          = var.media_compressor_notify_result.role_arn
  image_uri     = var.media_compressor_notify_result.image_uri
  package_type  = "Image"
  description   = "media-compressor の NotifyResult を実行する Lambda 関数"
  memory_size   = 256
  timeout       = 60 # 1 minute

  environment {
    variables = {
      SLACK_BOT_TOKEN = var.slack_bot_token
    }
  }
}

/************************************************************
media-compressor-invoker
************************************************************/
resource "aws_lambda_function" "media_compressor_invoker" {
  function_name = "media-compressor-invoker-${var.env}"
  role          = var.media_compressor_invoker.role_arn
  image_uri     = var.media_compressor_invoker.image_uri
  package_type  = "Image"
  description   = "S3アップロードをトリガーにmedia-compressorを起動する Lambda 関数"
  memory_size   = 256
  timeout       = 60 # 1 minute

  environment {
    variables = {
      STATE_MACHINE_ARN = var.media_compressor_state_machine_arn
    }
  }
}

resource "aws_lambda_permission" "s3_media_compressor" {
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.media_compressor_invoker.function_name
  principal     = "s3.amazonaws.com"
  source_arn    = "arn:aws:s3:::${var.media_compressor_invoker.trigger_bucket_name}"
}

resource "aws_s3_bucket_notification" "s3_media_compressor" {
  bucket = var.media_compressor_invoker.trigger_bucket_name
  lambda_function {
    lambda_function_arn = aws_lambda_function.media_compressor_invoker.arn
    events              = ["s3:ObjectCreated:*"]
    filter_prefix       = "input/"
  }
  depends_on = [aws_lambda_permission.s3_media_compressor]
}

/************************************************************
slack-metrics-api
************************************************************/
resource "aws_lambda_function" "slack_metrics_api" {
  function_name = "slack-metrics-api-${var.env}"
  role          = var.slack_metrics.role_arn
  image_uri     = var.slack_metrics.image_uri
  package_type  = "Image"
  description   = "Slack MetricsのAPIとなるLambda関数"
  memory_size   = 256
  timeout       = 60 # 1 minute

  environment {
    variables = {
      ENV  = var.env
      MODE = "api"
    }
  }
  vpc_config {
    ipv6_allowed_for_dual_stack = false
    security_group_ids = [
      var.slack_metrics.security_group_id
    ]
    subnet_ids = var.private_subnet_ids
  }
  lifecycle {
    ignore_changes = [image_uri]
  }
}

// MEMO: API Gateway module作成後にパーミッションを付与する
resource "aws_lambda_permission" "api_gateway_slack_metrics_api" {
  count         = var.slack_metrics.api_gateway_id != null ? 1 : 0
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.slack_metrics_api.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "arn:aws:execute-api:ap-northeast-1:${var.aws_account_id}:${var.slack_metrics.api_gateway_id}/*/*/*"
}

/************************************************************
slack-metrics-batch
************************************************************/
resource "aws_lambda_function" "slack_metrics_batch" {
  function_name = "slack-metrics-batch-${var.env}"
  role          = var.slack_metrics.role_arn
  image_uri     = var.slack_metrics.image_uri
  package_type  = "Image"
  description   = "Slack MetricsのBatchとなるLambda関数"
  memory_size   = 1024
  timeout       = 900 # 15 minutes

  environment {
    variables = {
      ENV  = var.env
      MODE = "batch"
    }
  }
  vpc_config {
    ipv6_allowed_for_dual_stack = false
    security_group_ids = [
      var.slack_metrics.security_group_id
    ]
    subnet_ids = var.private_subnet_ids
  }
  lifecycle {
    ignore_changes = [image_uri]
  }
}

/************************************************************
slack-metrics-worker
************************************************************/
resource "aws_lambda_function" "slack_metrics_worker" {
  function_name = "slack-metrics-worker-${var.env}"
  role          = var.slack_metrics.role_arn
  image_uri     = var.slack_metrics.image_uri
  package_type  = "Image"
  description   = "Slack Metricsの非同期WorkerとなるLambda関数"
  memory_size   = 1024
  timeout       = 180 # 3 minutes

  environment {
    variables = {
      ENV  = var.env
      MODE = "sqs"
    }
  }
  vpc_config {
    ipv6_allowed_for_dual_stack = false
    security_group_ids = [
      var.slack_metrics.security_group_id
    ]
    subnet_ids = var.private_subnet_ids
  }
  lifecycle {
    ignore_changes = [image_uri]
  }
}

resource "aws_lambda_event_source_mapping" "slack_metrics_worker" {
  count            = var.slack_metrics.sqs_arn != null ? 1 : 0
  event_source_arn = var.slack_metrics.sqs_arn
  function_name    = aws_lambda_function.slack_metrics_worker.function_name
  enabled          = true
  batch_size       = 10
}

/************************************************************
firehose-cwlogs-transformer
************************************************************/
resource "aws_lambda_function" "firehose_cwlogs_transformer" {
  function_name = "firehose-cwlogs-transformer-${var.env}"
  role          = var.firehose_cwlogs_transformer.role_arn
  image_uri     = var.firehose_cwlogs_transformer.image_uri
  package_type  = "Image"
  description   = "Kinesis FirehoseのCloudWatch Logsのログを変換するLambda関数"
  timeout       = 300 # 5 minutes
}

resource "aws_lambda_permission" "firehose_cwlogs_transformer" {
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.firehose_cwlogs_transformer.function_name
  principal     = "firehose.amazonaws.com"
  source_arn    = "arn:aws:firehose:ap-northeast-1:${var.aws_account_id}:*/*/*"
}
