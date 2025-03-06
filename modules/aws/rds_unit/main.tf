resource "aws_db_subnet_group" "subnet_group" {
  name       = var.subnet_group_name
  subnet_ids = var.private_subnet_ids
  tags = {
    "Name" = var.subnet_group_name
  }
}

resource "aws_db_parameter_group" "parameter_group" {
  name   = var.parameter_group_name
  family = var.family
  dynamic "parameter" {
    for_each = var.db_parameters
    content {
      name  = parameter.key
      value = parameter.value
    }
  }
}

resource "aws_db_instance" "main" {
  allocated_storage               = var.allocated_storage
  auto_minor_version_upgrade      = var.auto_minor_version_upgrade
  availability_zone               = var.availability_zone
  backup_retention_period         = var.backup_retention_period
  backup_window                   = var.backup_window
  copy_tags_to_snapshot           = var.copy_tags_to_snapshot
  ca_cert_identifier              = var.ca_cert_identifier
  db_name                         = var.db_name
  enabled_cloudwatch_logs_exports = var.enabled_cloudwatch_logs_exports
  apply_immediately               = true
  engine                          = var.engine
  engine_version                  = var.engine_version
  identifier                      = var.identifier
  instance_class                  = var.instance_class
  maintenance_window              = var.maintenance_window
  max_allocated_storage           = var.max_allocated_storage
  monitoring_interval             = var.monitoring_interval
  multi_az                        = var.multi_az
  network_type                    = "IPV4"
  performance_insights_enabled    = var.performance_insights_enabled
  skip_final_snapshot             = true
  storage_encrypted               = true
  storage_type                    = var.storage_type
  username                        = var.username
  password                        = random_password.db.result
  vpc_security_group_ids          = var.security_group_ids
  db_subnet_group_name            = aws_db_subnet_group.subnet_group.name
  parameter_group_name            = aws_db_parameter_group.parameter_group.name
}

resource "random_password" "db" {
  length  = 25
  special = false
}
