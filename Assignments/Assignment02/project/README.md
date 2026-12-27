# Assignment 02: Highly Available Web Infrastructure on AWS with Terraform and Nginx

## Architecture Overview
This project deploys a modular, secure web infrastructure in `ap-southeast-1` (Singapore) using Terraform:
- **VPC (`10.0.0.0/16`) & Public Subnet (`10.0.10.0/24`):** DNS enabled, Internet Gateway attached, and default route (`0.0.0.0/0`) routed to the IGW.
- **Security Groups:**
  - `nginx-sg`: Allows HTTP (`80`) and HTTPS (`443`) from `0.0.0.0/0` and SSH (`22`) from operator IP (`/32`).
  - `backend-sg`: Allows HTTP (`80`) **only** from `nginx-sg` and SSH (`22`) from operator IP (`/32`).
- **Nginx Reverse Proxy (`nginx-proxy`):** TLS 1.2/1.3 termination (self-signed X.509 cert), HTTP-to-HTTPS redirect (`301`), response caching (`/var/cache/nginx`), security headers, rate limiting (`2r/s`), and load balancing across `web-1` and `web-2` with `web-3` as `backup`.
- **Apache Backends (`web-1`, `web-2`, `web-3`):** Bootstrapped with `httpd` and IMDSv2 instance metadata.

## Deployment Steps
1. Copy `terraform.tfvars.example` to `terraform.tfvars` and configure `env_prefix`, `ami_id`, and `public_key`.
2. Run `terraform init`, `terraform fmt -recursive`, `terraform validate`, `terraform plan -out=assignment02.tfplan`, and `terraform apply assignment02.tfplan`.
3. Update `/etc/nginx/nginx.conf` upstream block with backend private IPs from `terraform output`, run `sudo nginx -t`, and reload Nginx.

## Module Inputs & Outputs
- **`modules/networking`:** Inputs (`vpc_id`, `default_route_table_id`, `subnet_cidr_block`, `availability_zone`, `env_prefix`); Outputs (`vpc_id`, `subnet_id`, `igw_id`, `route_table_id`).
- **`modules/security`:** Inputs (`vpc_id`, `env_prefix`, `my_ip`); Outputs (`nginx_sg_id`, `backend_sg_id`).
- **`modules/webserver`:** Inputs (`env_prefix`, `instance_name`, `instance_type`, `ami_id`, `availability_zone`, `subnet_id`, `security_group_id`, `public_key`, `script_path`, `instance_suffix`, `common_tags`); Outputs (`instance_id`, `public_ip`, `private_ip`).

## High Availability & Limitations
- **Failover:** `max_fails=1 fail_timeout=5s` routes traffic to `web-3` (`backup`) when `web-1` and `web-2` fail.
- **Limitations:** Single AZ (`ap-southeast-1a`), single Nginx reverse proxy instance, and self-signed TLS certificate.
