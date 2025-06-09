resource "aws_cloudfront_distribution" "slack_metrics" {
  aliases         = var.slack_metrics.aliases
  comment         = "slack-metrics-${var.env}"
  enabled         = true
  is_ipv6_enabled = true
  price_class     = "PriceClass_All"
  default_cache_behavior {
    allowed_methods          = ["GET", "HEAD"]
    cache_policy_id          = local.cache_policy_id.caching_disabled
    cached_methods           = ["GET", "HEAD"]
    compress                 = true
    origin_request_policy_id = local.origin_request_policy_id.all_viewer_except_host_header
    target_origin_id         = local.slack_metrics.origin_id_amplify
    viewer_protocol_policy   = "https-only"
  }
  ordered_cache_behavior {
    allowed_methods        = ["GET", "HEAD"]
    cache_policy_id        = local.cache_policy_id.caching_optimized
    cached_methods         = ["GET", "HEAD"]
    compress               = true
    path_pattern           = "/static/*"
    target_origin_id       = local.slack_metrics.origin_id_s3
    viewer_protocol_policy = "https-only"
  }
  origin {
    connection_attempts = 3
    connection_timeout  = 10
    domain_name         = var.slack_metrics.amplify_domain_name
    origin_id           = local.slack_metrics.origin_id_amplify
    custom_origin_config {
      http_port                = 80
      https_port               = 443
      origin_keepalive_timeout = 5
      origin_protocol_policy   = "https-only"
      origin_read_timeout      = 30
      origin_ssl_protocols     = ["TLSv1.2"]
    }
  }
  origin {
    connection_attempts      = 3
    connection_timeout       = 10
    domain_name              = var.slack_metrics.s3_domain_name
    origin_access_control_id = aws_cloudfront_origin_access_control.s3_slack_metrics.id
    origin_id                = local.slack_metrics.origin_id_s3
  }
  restrictions {
    geo_restriction {
      locations        = []
      restriction_type = "none"
    }
  }
  viewer_certificate {
    acm_certificate_arn      = var.slack_metrics.acm_certificate_arn
    minimum_protocol_version = "TLSv1.2_2021"
    ssl_support_method       = "sni-only"
  }
}

resource "aws_cloudfront_origin_access_control" "s3_slack_metrics" {
  name                              = "s3-slack-metrics-${var.env}"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_distribution" "kirara" {
  aliases         = var.kirara.aliases
  comment         = "kirara-${var.env}"
  enabled         = true
  is_ipv6_enabled = true
  price_class     = "PriceClass_All"
  default_cache_behavior {
    allowed_methods        = ["GET", "HEAD"]
    cache_policy_id        = local.cache_policy_id.caching_optimized
    cached_methods         = ["GET", "HEAD"]
    compress               = true
    target_origin_id       = local.kirara.origin_id_s3
    viewer_protocol_policy = "https-only"
  }
  origin {
    connection_attempts      = 3
    connection_timeout       = 10
    domain_name              = var.kirara.s3_domain_name
    origin_access_control_id = aws_cloudfront_origin_access_control.s3_kirara.id
    origin_id                = local.kirara.origin_id_s3
  }
  restrictions {
    geo_restriction {
      locations        = []
      restriction_type = "none"
    }
  }
  viewer_certificate {
    acm_certificate_arn      = var.kirara.acm_certificate_arn
    minimum_protocol_version = "TLSv1.2_2021"
    ssl_support_method       = "sni-only"
  }
}

resource "aws_cloudfront_origin_access_control" "s3_kirara" {
  name                              = "s3-kirara-${var.env}"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}
