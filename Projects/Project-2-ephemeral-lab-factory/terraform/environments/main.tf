terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

locals {
  lab_name = "${var.owner}-${var.environment}"
  common_tags = {
    Owner       = var.owner
    Environment = var.environment
    Profile     = var.profile
    ExpiresAt   = var.expires_at
    LabName     = local.lab_name
    ManagedBy   = "Terraform-Lab-Factory"
  }
}

module "network" {
  source = "../modules/network"

  lab_name    = local.lab_name
  admin_cidr  = var.admin_cidr
  client_cidr = var.client_cidr
  profile     = var.profile
  tags        = local.common_tags
}

module "lab_instance" {
  source = "../modules/lab_instance"

  lab_name          = local.lab_name
  owner             = var.owner
  environment       = var.environment
  profile           = var.profile
  instance_count    = var.instance_count
  expires_at        = var.expires_at
  subnet_id         = module.network.subnet_id
  security_group_id = module.network.security_group_id
  app_port          = module.network.app_port
  key_name          = var.key_name
}
