module "ec2_bastion" {
  source               = "../ec2_unit"
  name                 = "cp-bastion-${var.env}"
  subnet_id            = var.public_subnet_id
  iam_instance_profile = var.bastion.iam_instance_profile
  security_group_ids   = [var.bastion.security_group_id]
}

module "ec2_nat_1a" {
  source               = "../ec2_unit"
  name                 = "cp-nat-1a-${var.env}"
  subnet_id            = var.public_subnet_id
  iam_instance_profile = var.nat_1a.iam_instance_profile
  security_group_ids   = [var.nat_1a.security_group_id]
  source_dest_check    = false
}
