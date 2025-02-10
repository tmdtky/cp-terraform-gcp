resource "aws_instance" "main" {
  tags = {
    "Name" = var.name
  }
  ami                    = local.ami_amazon_linux_2023
  iam_instance_profile   = var.iam_instance_profile
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = var.security_group_ids
  source_dest_check      = var.enable_elastic_ip ? false : true
  root_block_device {
    delete_on_termination = true
    volume_size           = var.volume_size
    volume_type           = var.volume_type
  }
}

resource "aws_eip" "main" {
  count  = var.enable_elastic_ip ? 1 : 0
  domain = "vpc"
}

resource "aws_eip_association" "main" {
  count         = var.enable_elastic_ip ? 1 : 0
  instance_id   = aws_instance.main.id
  allocation_id = aws_eip.main[0].id
}

