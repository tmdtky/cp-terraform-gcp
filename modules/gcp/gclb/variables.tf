variable "env" {}
variable "project" {}
variable "default_domain" {
  type = string
}
variable "cloud_pratica" {
  type = object({
    certificate_map_link = string
  })
}
