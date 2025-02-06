resource "aws_sesv2_email_identity" "main" {
  email_identity         = var.domain
  configuration_set_name = aws_sesv2_configuration_set.main.configuration_set_name
}

resource "aws_sesv2_email_identity_mail_from_attributes" "main" {
  email_identity   = aws_sesv2_email_identity.main.email_identity
  mail_from_domain = "${var.mail_from_domain_prefix}.${var.domain}"
}

resource "aws_sesv2_configuration_set" "main" {
  configuration_set_name = "${var.identifier}-ses-configuration-set-${var.env}"

  reputation_options {
    reputation_metrics_enabled = true
  }
}
