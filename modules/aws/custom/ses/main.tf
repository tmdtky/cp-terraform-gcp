// SES ID
resource "aws_ses_domain_identity" "main" {
  domain = var.domain
}

// SES DKIM
resource "aws_ses_domain_dkim" "main" {
  domain = aws_ses_domain_identity.main.domain
}

// Route53 Record for SES DKIM
resource "aws_route53_record" "main_amazonses_dkim_record" {
  count   = 3
  zone_id = var.route53_zone_id
  name    = "${aws_ses_domain_dkim.main.dkim_tokens[count.index]}._domainkey"
  type    = "CNAME"
  ttl     = "300"
  records = ["${aws_ses_domain_dkim.main.dkim_tokens[count.index]}.dkim.amazonses.com"]
}

// SES Mail From
resource "aws_ses_domain_mail_from" "main" {
  count            = var.mail_from_domain_prefix != "" ? 1 : 0
  domain           = aws_ses_domain_identity.main.domain
  mail_from_domain = "${var.mail_from_domain_prefix}.${aws_ses_domain_identity.main.domain}"
}

// Route53 Record for SES Mail From MX
resource "aws_route53_record" "main_ses_domain_mail_from_mx" {
  count   = var.mail_from_domain_prefix != "" ? 1 : 0
  zone_id = var.route53_zone_id
  name    = var.mail_from_domain_prefix
  type    = "MX"
  ttl     = "300"
  records = ["10 feedback-smtp.${var.region}.amazonses.com"]
}

// Route53 Record for SES Mail From TXT
resource "aws_route53_record" "main_ses_domain_mail_from_txt" {
  count   = var.mail_from_domain_prefix != "" ? 1 : 0
  zone_id = var.route53_zone_id
  name    = var.mail_from_domain_prefix
  type    = "TXT"
  ttl     = "300"
  records = ["v=spf1 include:amazonses.com ~all"]
}

// Route53 Record for SES DMARC
resource "aws_route53_record" "main_ses_domain_dmarc_record" {
  zone_id = var.route53_zone_id
  name    = "_dmarc"
  type    = "TXT"
  ttl     = "300"
  records = ["v=DMARC1; p=none;"]
}

// SES Configuration Set
resource "aws_ses_configuration_set" "main" {
  name                       = "${var.identifier}-ses-configuration-set-${var.env}"
  reputation_metrics_enabled = true
}

// SES Event Destination
resource "aws_ses_event_destination" "main" {
  name                   = "${var.identifier}-ses-event-destination-${var.env}"
  configuration_set_name = aws_ses_configuration_set.main.name
  enabled                = true
  matching_types = [
    "bounce",
    "send",
    "click",
    "complaint",
    "delivery",
    "open",
    "reject",
    "renderingFailure",
  ]

  kinesis_destination {
    stream_arn = aws_kinesis_firehose_delivery_stream.main.arn
    role_arn   = var.ses_configuration_set_role_arn
  }
}

// Firehose for SES Log
resource "aws_kinesis_firehose_delivery_stream" "main" {
  name        = "${var.identifier}-ses-log-${var.env}"
  destination = "extended_s3"

  extended_s3_configuration {
    custom_time_zone    = "Asia/Tokyo"
    error_output_prefix = "error/{firehose:error-output-type}/"
    role_arn            = var.ses_log_firehose_role_arn
    bucket_arn          = var.ses_log_bucket_arn

    processing_configuration {
      enabled = "false"
    }
  }

  server_side_encryption {
    enabled = true
  }
}
