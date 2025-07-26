variable "env" {
  type = string
}
variable "dd_api_key" {
  type = string
}
variable "dd_app_key" {
  type = string
}
variable "dd_site" {
  type = string
}
variable "subnet_ids" {
  type = list(string)
}
variable "account_id" {
  type = string
}
variable "region" {
  type = string
}
variable "services" {
  type = map(object({
    image_tag : string
  }))

  default = {
    cost-aggregator = {
      image_tag = "a233be2"
    }
    cost-provider = {
      image_tag = "a233be2"
    }
  }
}
