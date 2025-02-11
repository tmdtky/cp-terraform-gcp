resource "aws_eip" "nat_1a" {
  domain = "vpc"
  tags = {
    "Name" = "cp-nat-1a-${var.env}"
  }
}

resource "aws_eip_association" "nat_1a" {
  allocation_id = aws_eip.nat_1a.id
  instance_id   = var.nat_1a_instance_id
}
