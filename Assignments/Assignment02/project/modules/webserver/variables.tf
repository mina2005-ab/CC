variable "env_prefix" {
  description = "Environment prefix for resource naming"
  type        = string
}

variable "instance_name" {
  description = "Logical name of the instance"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "ami_id" {
  description = "AMI ID for the EC2 instance"
  type        = string
}

variable "availability_zone" {
  description = "Availability zone for the EC2 instance"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID where the instance will be launched"
  type        = string
}

variable "security_group_id" {
  description = "Security group ID attached to the instance"
  type        = string
}

variable "public_key" {
  description = "Path to the SSH public key file"
  type        = string
}

variable "script_path" {
  description = "Relative path from root module to the user data script"
  type        = string
}

variable "instance_suffix" {
  description = "Unique suffix for the EC2 key pair name"
  type        = string
}

variable "common_tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
}
