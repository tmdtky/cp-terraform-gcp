
/************************************************************
Slack Metrics API (REST)
************************************************************/
resource "aws_api_gateway_rest_api" "slack_metrics" {
  name                         = "slack-metrics-${var.env}"
  disable_execute_api_endpoint = true
  endpoint_configuration {
    types = ["REGIONAL"]
  }
}

// リソース: /{proxy+}
resource "aws_api_gateway_resource" "slack_metrics_root" {
  rest_api_id = aws_api_gateway_rest_api.slack_metrics.id
  parent_id   = aws_api_gateway_rest_api.slack_metrics.root_resource_id
  path_part   = "{proxy+}"
}

// メソッド: ANY /{proxy+}
resource "aws_api_gateway_method" "slack_metrics_root_any" {
  rest_api_id = aws_api_gateway_rest_api.slack_metrics.id
  resource_id = aws_api_gateway_resource.slack_metrics_root.id
  http_method = "ANY"
  request_parameters = {
    "method.request.path.proxy" = true
  }
  authorization = "NONE"
  // AWS 応用コース のCognitoチャプターでは以下を有効にする
  # authorization = "COGNITO_USER_POOLS"
  # authorizer_id = aws_api_gateway_authorizer.cognito_slack_metrics.id
}

// Lambda関数とのProxy統合: ANY /{proxy+}
resource "aws_api_gateway_integration" "slack_metrics_root_any" {
  rest_api_id = aws_api_gateway_rest_api.slack_metrics.id
  resource_id = aws_api_gateway_resource.slack_metrics_root.id
  http_method = aws_api_gateway_method.slack_metrics_root_any.http_method

  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  content_handling        = "CONVERT_TO_TEXT"
  uri                     = var.slack_metrics.lambda_invoke_arn
}

// ステージ: $default
resource "aws_api_gateway_stage" "slack_metrics_default" {
  rest_api_id   = aws_api_gateway_rest_api.slack_metrics.id
  stage_name    = "default"
  deployment_id = aws_api_gateway_deployment.slack_metrics.id
}

// カスタムドメイン
resource "aws_api_gateway_domain_name" "slack_metrics" {
  domain_name              = var.slack_metrics.domain_name
  regional_certificate_arn = var.main_certificate_arn
  endpoint_configuration {
    types = ["REGIONAL"]
  }
}

// カスタムドメインとAPIのマッピング
resource "aws_apigatewayv2_api_mapping" "slack_metrics" {
  api_id      = aws_api_gateway_rest_api.slack_metrics.id
  domain_name = aws_api_gateway_domain_name.slack_metrics.domain_name
  stage       = aws_api_gateway_stage.slack_metrics_default.stage_name
}

// デプロイ
resource "aws_api_gateway_deployment" "slack_metrics" {
  rest_api_id = aws_api_gateway_rest_api.slack_metrics.id
  triggers = {
    redeployment = sha1(jsonencode([
      var.slack_metrics.deploy_version
    ]))
  }
  lifecycle {
    create_before_destroy = true
  }
}

// オーソライザー
resource "aws_api_gateway_authorizer" "cognito_slack_metrics" {
  name          = "cognito-slack-metrics-${var.env}"
  rest_api_id   = aws_api_gateway_rest_api.slack_metrics.id
  type          = "COGNITO_USER_POOLS"
  provider_arns = [var.slack_metrics.cognito_user_pool_arn]
}
