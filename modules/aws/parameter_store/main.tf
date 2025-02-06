resource "aws_ssm_parameter" "image_tag_slack_metrics" {
  name  = "image-tag-slack-metrics-${var.env}"
  type  = "String"
  value = ""
  lifecycle {
    ignore_changes = [value]
  }
}

resource "aws_ssm_parameter" "image_tag_db_migrator" {
  name  = "image-tag-db-migrator-${var.env}"
  type  = "String"
  value = ""
  lifecycle {
    ignore_changes = [value]
  }
}
