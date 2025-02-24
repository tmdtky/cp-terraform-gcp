resource "aws_ssm_parameter" "image_tag_slack_metrics" {
  name  = "image-tag-slack-metrics-${var.env}"
  type  = "String"
  value = "value"
  lifecycle {
    ignore_changes = [value]
  }
}

resource "aws_ssm_parameter" "image_tag_db_migrator" {
  name  = "image-tag-db-migrator-${var.env}"
  type  = "String"
  value = "value"
  lifecycle {
    ignore_changes = [value]
  }
}

resource "aws_ssm_parameter" "ecspresso_private_subnet_id_1a" {
  name  = "/ecspresso-${var.env}/private-subnet-id-1a"
  type  = "String"
  value = "value"
  lifecycle {
    ignore_changes = [value]
  }
}

resource "aws_ssm_parameter" "ecspresso_private_subnet_id_1c" {
  name  = "/ecspresso-${var.env}/private-subnet-id-1c"
  type  = "String"
  value = "value"
  lifecycle {
    ignore_changes = [value]
  }
}

resource "aws_ssm_parameter" "ecspresso_s3_arn_config" {
  name  = "/ecspresso-${var.env}/s3-arn-cp-config"
  type  = "String"
  value = "value"
  lifecycle {
    ignore_changes = [value]
  }
}

resource "aws_ssm_parameter" "ecspresso_aws_account_id" {
  name  = "/ecspresso-${var.env}/aws-account-id"
  type  = "String"
  value = "value"
  lifecycle {
    ignore_changes = [value]
  }
}

resource "aws_ssm_parameter" "ecspresso_sg_id_slack_metrics_backend" {
  name  = "/ecspresso-${var.env}/sg-id-slack-metrics-backend"
  type  = "String"
  value = "value"
  lifecycle {
    ignore_changes = [value]
  }
}

resource "aws_ssm_parameter" "ecspresso_target_group_arn_slack_metrics_api" {
  name  = "/ecspresso-${var.env}/target-group-arn-slack-metrics-api"
  type  = "String"
  value = "value"
  lifecycle {
    ignore_changes = [value]
  }
}
