terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    http = {
      source  = "hashicorp/http"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

variable "aws_region" {
  description = "AWS region for deploying resources"
  type        = string
  default     = "ap-southeast-1"
}

variable "availability_zone" {
  description = "Availability zone for the public subnet and EC2 instances"
  type        = string
  default     = "ap-southeast-1a"
}

variable "ami_id" {
  description = "Amazon Linux 2023 x86-64 AMI ID in Singapore"
  type        = string
}

variable "vpc_cidr_block" {
  description = "CIDR block for the VPC"
  type        = string
  validation {
    condition     = can(cidrhost(var.vpc_cidr_block, 0))
    error_message = "Must be a valid IPv4 CIDR block."
  }
}

variable "subnet_cidr_block" {
  description = "CIDR block for the public subnet within the VPC"
  type        = string
  validation {
    condition     = can(cidrhost(var.subnet_cidr_block, 0))
    error_message = "Must be a valid IPv4 CIDR block."
  }
}

variable "env_prefix" {
  description = "Environment prefix for naming and tagging resources"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "public_key" {
  description = "Path to the SSH public key file"
  type        = string
}

variable "backend_servers" {
  description = "List of backend Apache server configurations"
  type = list(object({
    name        = string
    suffix      = string
    script_path = string
  }))
  validation {
    condition     = toset([for s in var.backend_servers : s.name]) == toset(["web-1", "web-2", "web-3"])
    error_message = "backend_servers must contain the exact distinct names web-1, web-2, and web-3."
  }
}
