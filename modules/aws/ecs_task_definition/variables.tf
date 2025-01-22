variable "family" {
  type = string
}
variable "cpu" {
  type = number
}
variable "memory" {
  type = number
}
variable "execution_role_arn" {
  type = string
}
variable "task_role_arn" {
  type = string
}
variable "container_definitions" {
  type = list(object)
}
