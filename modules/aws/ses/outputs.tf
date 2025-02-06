output "dkim_tokens" {
  value = aws_sesv2_email_identity.main.dkim_signing_attributes[0].tokens
}
