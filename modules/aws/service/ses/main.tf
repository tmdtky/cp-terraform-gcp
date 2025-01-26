resource "aws_ses_domain_identity" "main" {
  domain = var.domain
}


resource "aws_ses_domain_dkim" "main" {
  domain = aws_ses_domain_identity.main.domain
}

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

resource "aws_ses_domain_mail_from" "main" {
  domain           = aws_ses_domain_identity.main.domain
  mail_from_domain = "mail.${aws_ses_domain_identity.main.domain}"
}

resource "aws_route53_record" "main_ses_domain_mail_from_mx" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = var.mail_from_domain_prefix
  type    = "MX"
  ttl     = "300"
  records = ["10 feedback-smtp.${var.region}.amazonses.com"]
}

resource "aws_route53_record" "main_ses_domain_mail_from_txt" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = var.mail_from_domain_prefix
  type    = "TXT"
  ttl     = "300"
  records = ["v=spf1 include:amazonses.com ~all"]
}
