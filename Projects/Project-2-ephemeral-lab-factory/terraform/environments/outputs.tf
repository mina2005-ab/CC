output "lab_name" {
  value = local.lab_name
}

output "vpc_id" {
  value = module.network.vpc_id
}

output "subnet_id" {
  value = module.network.subnet_id
}

output "security_group_id" {
  value = module.network.security_group_id
}

output "app_port" {
  value = module.network.app_port
}

output "instance_ids" {
  value = module.lab_instance.instance_ids
}

output "public_ips" {
  value = module.lab_instance.public_ips
}

output "profile" {
  value = module.lab_instance.profile
}

output "landing_page_urls" {
  value = module.lab_instance.landing_page_urls
}
