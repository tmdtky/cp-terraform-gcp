output "dns_name_cloud_pratica" {
  value = aws_lb.cloud_pratica.dns_name
}

// 東京リージョンのゾーンID(固定)
output "zone_id_ap_northeast_1" {
  value = "Z14GRHDCWA56QT"
}
