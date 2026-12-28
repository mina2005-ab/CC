variable "lab_name" {
  description = "Unique lab name (e.g., team-03-dev)"
  type        = string
}

variable "owner" {
  description = "Responsible student or team"
  type        = string
}

variable "environment" {
  description = "Lab environment type (dev, test, demo)"
  type        = string

  validation {
    condition     = contains(["dev", "test", "demo"], var.environment)
    error_message = "Environment must be one of: dev, test, demo."
  }
}

variable "profile" {
  description = "Software profile to install (web, php, devops)"
  type        = string

  validation {
    condition     = contains(["web", "php", "devops"], var.profile)
    error_message = "Profile must be one of: web, php, devops."
  }
}

variable "instance_count" {
  description = "Number of EC2 instances (1 to 3)"
  type        = number

  validation {
    condition     = var.instance_count >= 1 && var.instance_count <= 3
    error_message = "Instance count must be between 1 and 3."
  }
}

variable "expires_at" {
  description = "Lab expiry timestamp in UTC (e.g., 2026-12-28T12:00:00Z)"
  type        = string

  validation {
    condition     = can(regex("^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$", var.expires_at))
    error_message = "ExpiresAt must be a valid UTC ISO-8601 timestamp (YYYY-MM-DDTHH:MM:SSZ)."
  }
}

variable "subnet_id" {
  description = "Subnet ID from network module"
  type        = string
}

variable "security_group_id" {
  description = "Security group ID from network module"
  type        = string
}

variable "app_port" {
  description = "Landing page port from network module"
  type        = number
}

variable "key_name" {
  description = "Existing AWS EC2 Key Pair name"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}
