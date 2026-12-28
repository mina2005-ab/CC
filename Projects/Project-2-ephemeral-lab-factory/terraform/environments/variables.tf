variable "aws_region" {
  description = "AWS region to deploy the lab"
  type        = string
  default     = "ap-southeast-1"
}

variable "owner" {
  description = "Responsible student or team"
  type        = string
}

variable "environment" {
  description = "Lab environment (dev, test, demo)"
  type        = string
}

variable "profile" {
  description = "Software profile (web, php, devops)"
  type        = string
}

variable "instance_count" {
  description = "Number of instances (1 to 3)"
  type        = number
  default     = 1
}

variable "expires_at" {
  description = "UTC expiry timestamp (YYYY-MM-DDTHH:MM:SSZ)"
  type        = string
}

variable "admin_cidr" {
  description = "Admin CIDR allowed for SSH"
  type        = string
}

variable "client_cidr" {
  description = "Test client CIDR allowed for HTTP landing page"
  type        = string
}

variable "key_name" {
  description = "AWS EC2 Key Pair name"
  type        = string
}
