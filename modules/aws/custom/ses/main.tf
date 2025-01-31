// SES Configuration Set
resource "aws_sesv2_configuration_set" "main" {
  configuration_set_name = "${var.identifier}-ses-configuration-set-${var.env}"

  reputation_options {
    reputation_metrics_enabled = true
  }
}

// SES ID
resource "aws_sesv2_email_identity" "main" {
  email_identity = var.domain
  configuration_set_name = aws_sesv2_configuration_set.main.configuration_set_name
}

// SES DKIM
//resource "aws_ses_domain_dkim" "main" {
//  domain = aws_ses_domain_identity.main.domain
//}

// Route53 Record for SES DKIM
resource "aws_route53_record" "main_amazonses_dkim_record" {
  count   = 3
  zone_id = var.route53_zone_id
  name    = "${element(aws_sesv2_email_identity.main.dkim_signing_attributes[0].tokens, count.index)}._domainkey"
  type    = "CNAME"
  ttl     = "300"
  records = ["${element(aws_sesv2_email_identity.main.dkim_signing_attributes[0].tokens, count.index)}.dkim.amazonses.com"]
}

// SES Mail From
resource "aws_sesv2_email_identity_mail_from_attributes" "main" {
  count            = var.mail_from_domain_prefix != "" ? 1 : 0
  email_identity   = aws_sesv2_email_identity.main.email_identity
  mail_from_domain = "${var.mail_from_domain_prefix}.${var.domain}"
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

// SES Event Destination
resource "aws_sesv2_configuration_set_event_destination" "main" {
  configuration_set_name = aws_sesv2_configuration_set.main.configuration_set_name
  event_destination_name = "${var.identifier}-ses-event-destination-${var.env}"

  event_destination {
    kinesis_firehose_destination {
      delivery_stream_arn = aws_kinesis_firehose_delivery_stream.main.arn
      iam_role_arn        = var.ses_configuration_set_role_arn
    }

    enabled              = true
    matching_event_types = [
      "BOUNCE",
      "SEND",
      "CLICK",
      "COMPLAINT",
      "DELIVERY",
      "OPEN",
      "REJECT",
      "RENDERING_FAILURE",
    ]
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
