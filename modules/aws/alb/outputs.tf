output "dns_name_main" {
  value = aws_lb.main.dns_name
}

// 東京リージョンのゾーンID(固定)
output "zone_id_ap_northeast_1" {
  value = "Z14GRHDCWA56QT"
}
