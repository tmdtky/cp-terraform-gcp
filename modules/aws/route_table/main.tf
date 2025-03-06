/************************************************************
public route table
************************************************************/
resource "aws_route_table" "route_table_public" {
  vpc_id = var.vpc_id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = var.internet_gateway_id
  }

  tags = {
    Name = "cp-rtb-public-${var.env}"
  }
}

resource "aws_route_table_association" "public" {
  for_each       = { for subnet_id in var.public_subnet_ids : "${subnet_id}/${aws_route_table.route_table_public.id}" => subnet_id }
  route_table_id = aws_route_table.route_table_public.id
  subnet_id      = each.value
  depends_on = [
    aws_route_table.route_table_public,
  ]
}

/************************************************************
private route table
************************************************************/
resource "aws_route_table" "route_table_private" {
  vpc_id = var.vpc_id

  route {
    cidr_block           = "0.0.0.0/0"
    network_interface_id = var.nat_network_interface_id
  }

  tags = {
    Name = "cp-rtb-private-${var.env}"
  }
}

resource "aws_route_table_association" "private" {
  for_each       = { for subnet_id in var.private_subnet_ids : "${subnet_id}/${aws_route_table.route_table_private.id}" => subnet_id }
  route_table_id = aws_route_table.route_table_private.id
  subnet_id      = each.value
  depends_on = [
    aws_route_table.route_table_private,
  ]
}
