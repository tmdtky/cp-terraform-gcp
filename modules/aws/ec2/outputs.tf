output "id_nat_1a" {
  value = module.ec2_nat_1a.id
}
output "id_bastion" {
  value = module.ec2_bastion.id
}
output "network_interface_id_nat_1a" {
  value = module.ec2_nat_1a.network_interface_id
}

