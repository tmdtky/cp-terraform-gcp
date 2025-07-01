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
  description   = "Media Compressor の Compress Image を実行する Lambda 関数"
  memory_size   = 512
  timeout       = 300 # 5 minutes
}
