

/************************************************************
Slack Metrics API
************************************************************/
resource "aws_apigatewayv2_api" "slack_metrics" {
  name          = "slack-metrics-${var.env}"
  protocol_type = "HTTP"
}

// 統合: API Gatewayと Lambdaを紐付ける
resource "aws_apigatewayv2_integration" "slack_metrics" {
  api_id                 = aws_apigatewayv2_api.slack_metrics.id
  integration_uri        = var.slack_metrics.lambda_function_arn
  integration_type       = "AWS_PROXY"
  payload_format_version = "2.0"
}

// defaultルート: $defaultにすることで全てのリクエストをこのルートに流す
resource "aws_apigatewayv2_route" "slack_metrics_default" {
  api_id    = aws_apigatewayv2_api.slack_metrics.id
  route_key = "$default"
  target    = "integrations/${aws_apigatewayv2_integration.slack_metrics.id}"
}

// カスタムドメイン
resource "aws_apigatewayv2_domain_name" "slack_metrics" {
  domain_name = var.slack_metrics.domain_name
  domain_name_configuration {
    security_policy = "TLS_1_2"
    certificate_arn = var.main_certificate_arn
    endpoint_type   = "REGIONAL"
  }
}

// ドメイン名とAPIの紐付け
resource "aws_apigatewayv2_api_mapping" "slack_metrics" {
  domain_name = aws_apigatewayv2_domain_name.slack_metrics.id
  api_id      = aws_apigatewayv2_api.slack_metrics.id
  stage       = "$default"
}
