/************************************************************
sf-order-calculator
************************************************************/
resource "aws_lambda_function" "practice_lambda_calculate" {
  function_name = "practice-lambda-calculate-${var.env}"
  role          = var.practice_lambda_calculate.role_arn
  image_uri     = var.practice_lambda_calculate.image_uri
  package_type  = "Image"
  description   = "Step Functions practice-lambda の Calculate を実行する Lambda 関数"
  timeout       = 60 # 1 minute
}
