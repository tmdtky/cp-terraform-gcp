variable "env" {}
variable "project" {}
variable "cloud_pratica_backend" {
  type = object({
    block_ip_ranges = list(string)
  })
}
