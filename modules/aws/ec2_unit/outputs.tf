output "id" {
  value = aws_instance.main.id
}

output "network_interface_id" {
  value = aws_instance.main.primary_network_interface_id
}
