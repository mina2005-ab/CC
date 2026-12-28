data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

locals {
  mandatory_tags = {
    Owner       = var.owner
    Environment = var.environment
    Profile     = var.profile
    ExpiresAt   = var.expires_at
    LabName     = var.lab_name
    ManagedBy   = "Terraform-Lab-Factory"
  }
}

resource "aws_instance" "lab_node" {
  count                  = var.instance_count
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [var.security_group_id]
  key_name               = var.key_name

  lifecycle {
    precondition {
      condition     = timecmp(var.expires_at, timestamp()) > 0
      error_message = "ExpiresAt must be a future UTC timestamp."
    }
  }

  tags = merge(local.mandatory_tags, {
    Name = "${var.lab_name}-node-${count.index + 1}"
  })
}
