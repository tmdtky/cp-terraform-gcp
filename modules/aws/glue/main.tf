resource "aws_glue_catalog_database" "audit_log" {
  catalog_id = var.aws_account_id
  name       = "audit_log_${var.env}"
  region     = "ap-northeast-1"
  create_table_default_permission {
    permissions = ["ALL"]
    principal {
      data_lake_principal_identifier = "IAM_ALLOWED_PRINCIPALS"
    }
  }
}

resource "aws_glue_crawler" "audit_log_slack_metrics" {
  name          = "audit-log-slack-metrics-${var.env}"
  database_name = aws_glue_catalog_database.audit_log.name
  region        = "ap-northeast-1"
  classifiers   = []
  configuration = jsonencode({
    CrawlerOutput = {
      Tables = {
        TableThreshold = 1
      }
    }
    CreatePartitionIndex = true
    Grouping = {
      TableGroupingPolicy = "CombineCompatibleSchemas"
    }
    Version = 1
  })
  role = var.iam_role_name_crawler_audit_log
  recrawl_policy {
    recrawl_behavior = "CRAWL_NEW_FOLDERS_ONLY"
  }
  s3_target {
    path = "s3://cp-audit-log-${var.env}/parquet/slack_metrics/"
  }
  schema_change_policy {
    delete_behavior = "LOG"
    update_behavior = "LOG"
  }
}
