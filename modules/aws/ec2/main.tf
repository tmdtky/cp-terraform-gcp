resource "aws_instance" "main" {
  tags = {
    "Name" = var.name
  }
  ami                    = local.ami_amazon_linux_2023
  iam_instance_profile   = var.iam_instance_profile
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = var.security_group_ids
  source_dest_check      = var.source_dest_check
  root_block_device {
    delete_on_termination = true
    volume_size           = var.volume_size
    volume_type           = var.volume_type
  }
}
