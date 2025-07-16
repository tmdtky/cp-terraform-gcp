

/************************************************************
Slack Metrics API
************************************************************/
resource "aws_apigatewayv2_api" "slack_metrics" {
  name          = "slack-metrics-${var.env}"
  protocol_type = "HTTP"
}

resource "aws_apigatewayv2_integration" "slack_metrics" {
  api_id                 = aws_apigatewayv2_api.slack_metrics.id
  integration_uri        = var.slack_metrics.lambda_function_arn
  integration_type       = "AWS_PROXY"
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "slack_metrics_default" {
  api_id    = aws_apigatewayv2_api.slack_metrics.id
  route_key = "$default"
  target    = "integrations/${aws_apigatewayv2_integration.slack_metrics.id}"
}
