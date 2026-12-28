output "instance_ids" {
  description = "List of EC2 instance IDs"
  value       = aws_instance.lab_node[*].id
}

output "public_ips" {
  description = "List of public IP addresses"
  value       = aws_instance.lab_node[*].public_ip
}

output "profile" {
  description = "Selected software profile"
  value       = var.profile
}

output "landing_page_urls" {
  description = "Published landing-page URLs for each instance"
  value = [
    for ip in aws_instance.lab_node[*].public_ip :
    var.app_port == 80 ? "http://${ip}/" : "http://${ip}:${var.app_port}/"
  ]
}
