variable "env" {}

variable "system_maintenance" {
  type = object({
    enabled  = bool
    ip_sets  = list(string)
    end_time = string
  })
}
