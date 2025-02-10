resource "aws_route_table" "route_table" {
  vpc_id = var.vpc_id

  dynamic "route" {
    for_each = var.routes
    content {
      cidr_block                = route.value.cidr_block
      gateway_id                = route.value.internet_gateway_id
      nat_gateway_id            = route.value.nat_gateway_id
      vpc_peering_connection_id = route.value.vpc_peering_connection_id
      network_interface_id      = route.value.network_interface_id
    }
  }
  tags = {
    Name = var.name
  }
}

// MEMO: for_eachでは動的なリソースを割り当てられないので、先にroute_tableのみのapplyを行う
resource "aws_route_table_association" "association" {
  for_each       = { for subnet_id in var.subnet_ids : "${subnet_id}/${aws_route_table.route_table.id}" => subnet_id }
  route_table_id = aws_route_table.route_table.id
  subnet_id      = each.value
}
