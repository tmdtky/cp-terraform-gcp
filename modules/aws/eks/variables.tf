variable "env" {
  type = string
}
variable "private_subnet_ids" {
  type = list(string)
}
variable "cloud_pratica" {
  type = object({
    cluster_role_arn     = string
    node_role_arn        = string
    node_instance_type   = string
    eso_role_arn         = string
    db_migrator_role_arn = string
  })
}
