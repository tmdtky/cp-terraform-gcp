variable "env" {
  type = string
}
variable "engine" {
  type        = string
  description = "DBエンジン"
}
variable "subnet_group_name" {
  type        = string
  description = "DBサブネットグループ名"
}
variable "family" {
  type        = string
  description = "エンジンバージョン"
}
variable "parameter_group_name" {
  type        = string
  description = "DBパラメータグループ名"
}
variable "allocated_storage" {
  type        = number
  description = "DBストレージ容量"
  default     = 20
}
variable "auto_minor_version_upgrade" {
  type        = bool
  default     = true
  description = "マイナーバージョンアップグレードを自動で行うか"
}
variable "backup_retention_period" {
  type        = number
  default     = 1
  description = "バックアップ保持期間(日)"
}
variable "backup_window" {
  type        = string
  description = "RDSのバックアップが作成される時間"
  default     = "16:00-19:00" # JST 1 AM - 4 AM
}
variable "copy_tags_to_snapshot" {
  type        = bool
  default     = true
  description = "スナップショットにタグをコピーするか"
}
variable "ca_cert_identifier" {
  type        = string
  default     = "rds-ca-rsa2048-g1"
  description = "CA証明書の識別子"
}
variable "db_name" {
  type        = string
  description = "DB名"
  default     = ""
}
variable "multi_az" {
  type        = bool
  default     = true
  description = "DBをマルチAZに配置するか"
}
variable "availability_zone" {
  type        = string
  description = "DBの可用性ゾーン"
  default     = "ap-northeast-1a"
}
variable "engine_version" {
  type        = string
  description = "エンジンバージョン"
}
variable "identifier" {
  type        = string
  description = "RDSインスタンス名"
}
variable "enabled_cloudwatch_logs_exports" {
  type        = list(string)
  description = "CloudWatch Logsのエクスポート設定"
  default     = []
}
variable "instance_class" {
  type        = string
  description = "RDSインスタンスクラス"
}
variable "maintenance_window" {
  type        = string
  default     = ""
  description = "メンテナンスウィンドウ"
}
variable "monitoring_interval" {
  type        = number
  default     = 0
  description = "モニタリング間隔(秒)"
}
variable "performance_insights_enabled" {
  type        = bool
  default     = true
  description = "パフォーマンスインサイトを有効にするか"
}
variable "deletion_protection" {
  type        = bool
  default     = true
  description = "削除保護を有効にするか"
}
variable "username" {
  type        = string
  description = "DBユーザー名"
}
variable "security_group_ids" {
  type        = list(string)
  description = "RDSインスタンスに紐づけるセキュリティグループID"
}
variable "private_subnet_ids" {
  type        = list(string)
  description = "RDSインスタンスに紐づけるプライベートサブネットIDs"
}
variable "db_parameters" {
  type = map(object({
    name  = string
    value = string
  }))
  default = {}
}
variable "max_allocated_storage" {
  type        = number
  default     = 1000
  description = "最大ストレージ容量"
}
variable "storage_type" {
  type        = string
  default     = "gp2"
  description = "ストレージタイプ"
}
