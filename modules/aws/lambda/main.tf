/************************************************************
sf-order-calculator
************************************************************/
resource "aws_lambda_function" "sf_order_calculator" {
  function_name = "sf-order-calculator-${var.env}"
  role          = var.sf_order_calculator.role_arn
  image_uri     = var.sf_order_calculator.image_uri
  package_type  = "Image"
  description   = "Step Functions の Calculate を実行する Lambda 関数"
  timeout       = 60 # 1 minute
}
