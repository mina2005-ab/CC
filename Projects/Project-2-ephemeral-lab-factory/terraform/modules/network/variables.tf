variable "lab_name" {
  description = "Unique lab identifier (e.g., team-03-dev)"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the lab VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidr" {
  description = "CIDR block for the public subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "admin_cidr" {
  description = "Authorized CIDR for SSH access"
  type        = string
}

variable "client_cidr" {
  description = "Authorized CIDR for HTTP landing page access"
  type        = string
}

variable "profile" {
  description = "Software profile (web, php, devops)"
  type        = string
}

variable "tags" {
  description = "Mandatory lab tags"
  type        = map(string)
}
