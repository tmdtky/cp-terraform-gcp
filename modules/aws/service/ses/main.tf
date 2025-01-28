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
  zone_id = data.aws_route53_zone.main.zone_id
  name    = "${aws_ses_domain_dkim.main.dkim_tokens[count.index]}._domainkey"
  type    = "CNAME"
  ttl     = "300"
  records = ["${aws_ses_domain_dkim.main.dkim_tokens[count.index]}.dkim.amazonses.com"]
}

data "aws_route53_zone" "main" {
  name = var.domain
}

// SES Mail From
resource "aws_ses_domain_mail_from" "main" {
  domain           = aws_ses_domain_identity.main.domain
  mail_from_domain = "mail.${aws_ses_domain_identity.main.domain}"
}

// Route53 Record for SES Mail From MX
resource "aws_route53_record" "main_ses_domain_mail_from_mx" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = var.mail_from_domain_prefix
  type    = "MX"
  ttl     = "300"
  records = ["10 feedback-smtp.${var.region}.amazonses.com"]
}

// Route53 Record for SES Mail From TXT
resource "aws_route53_record" "main_ses_domain_mail_from_txt" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = var.mail_from_domain_prefix
  type    = "TXT"
  ttl     = "300"
  records = ["v=spf1 include:amazonses.com ~all"]
}

// Route53 Record for SES DMARC
resource "aws_route53_record" "main_ses_domain_dmarc_record" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = "_dmarc"
  type    = "TXT"
  ttl     = "300"
  records = ["v=DMARC1; p=none;"]
}

// SES Configuration Set
resource "aws_ses_configuration_set" "main" {
  name                       = "cp-ses-configuration-set-${var.env}"
  reputation_metrics_enabled = true
}

// SES Event Destination
resource "aws_ses_event_destination" "main" {
  name                   = "cp-ses-event-destination-${var.env}"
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
    role_arn   = data.aws_iam_role.ses_configuration_set_role.arn
  }
}

// IAM Role of SES Configuration Set
data "aws_iam_role" "ses_configuration_set_role" {
  name = "SES_Configuration_Sets"
}

// Firehose for SES Log
resource "aws_kinesis_firehose_delivery_stream" "main" {
  name        = "cp-ses-log-${var.env}"
  destination = "extended_s3"

  extended_s3_configuration {
    custom_time_zone    = "Asia/Tokyo"
    error_output_prefix = "error/{firehose:error-output-type}/"
    role_arn            = data.aws_iam_role.ses_log_firehose_role.arn
    bucket_arn          = aws_s3_bucket.main.arn

    processing_configuration {
      enabled = "false"
    }
  }

  server_side_encryption {
    enabled = true
  }
}

// IAM Role of Firehose for SES Log
data "aws_iam_role" "ses_log_firehose_role" {
  name = "KinesisFirehoseServiceRole-PUT-S3-B-ap-northeast-1-1737038295355"
}

// S3 Bucket for SES Log
resource "aws_s3_bucket" "main" {
  bucket = "cp-ses-log-${var.env}"
}
