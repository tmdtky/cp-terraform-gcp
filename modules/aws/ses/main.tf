resource "aws_sesv2_email_identity" "main" {
  email_identity         = var.domain
}

resource "aws_sesv2_email_identity_mail_from_attributes" "main" {
  email_identity   = aws_sesv2_email_identity.main.email_identity
  mail_from_domain = "${var.mail_from_domain_prefix}.${var.domain}"
}
