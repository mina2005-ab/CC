output "vpc_id" {
  description = "ID of the created VPC"
  value       = aws_vpc.lab_vpc.id
}

output "subnet_id" {
  description = "ID of the public subnet"
  value       = aws_subnet.lab_public_subnet.id
}

output "security_group_id" {
  description = "ID of the profile-aware security group"
  value       = aws_security_group.lab_sg.id
}

output "app_port" {
  description = "Assigned landing page port for the selected profile"
  value       = local.app_port
}
