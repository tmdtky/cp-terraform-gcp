resource "aws_eip" "nat_gateway" {
  tags = {
    Name = var.name
  }
}

resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat_gateway.id
  subnet_id     = var.subnet_id

  tags = {
    Name = var.name
  }
}
