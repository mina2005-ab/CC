# Project 2: Tag-Driven Ephemeral Lab Environment Factory

## Overview
An automated, self-cleaning AWS lab provisioning factory built with **Terraform**, **Ansible**, **Bash**, and **Cron**. Instructors or lab administrators can provision isolated, profile-configured EC2 lab environments on demand with a strict UTC expiration timestamp (`ExpiresAt`), after which a scheduled controller automatically destroys expired labs without affecting active environments.

## Architecture & Workflow
- **Controller (Codespace / Linux Host):** Runs Terraform, Ansible, Bash lifecycle scripts, and Cron scheduler.
- **Terraform (`terraform/`):**
  - `modules/network`: Provisions dedicated VPC, Public Subnet, Internet Gateway, Route Table, and profile-aware Security Group.
  - `modules/lab_instance`: Provisions 1 to 3 Ubuntu 22.04 EC2 instances enforcing `Owner`, `Environment`, `Profile`, and future UTC `ExpiresAt` tags.
  - `environments/`: Isolates each lab in its own dedicated Terraform workspace (`<owner>-<env>`).
- **Ansible (`ansible/`):**
  - `inventory/aws_ec2.yml`: Dynamic EC2 inventory plugin grouping hosts by `Owner`, `Environment`, and `Profile`.
  - `roles/common`: Validates mandatory tags on every host before configuration.
  - `roles/web`: Installs Nginx and renders an HTML landing page on port `80`.
  - `roles/php`: Installs Nginx + PHP-FPM and renders a PHP status page on port `80`.
  - `roles/devops`: Installs Docker + Docker Compose and serves a containerized landing page on port `8080` without host Nginx.
- **Lifecycle Scripts (`scripts/`):**
  - `provision-lab.sh`: Creates Terraform workspace, applies infrastructure, registers metadata, and runs Ansible.
  - `verify-lab.sh`: Verifies AWS EC2 tags and checks HTTP 200 landing page output.
  - `destroy-lab.sh`: Destroys a specific lab workspace safely (prompts `yes` manually, supports `--auto` for Cron).
  - `expire-labs.sh`: Evaluates UTC `ExpiresAt` timestamps every minute using `flock` concurrency locks and triggers automatic teardown.

## Mandatory Tag Contract
| Tag Key | Allowed Values / Format | Purpose |
| :--- | :--- | :--- |
| `Owner` | Student or team identifier (e.g., `team-03`) | Ownership tracking & inventory filtering |
| `Environment` | `dev`, `test`, `demo` | Environment classification & workspace isolation |
| `Profile` | `web`, `php`, `devops` | Determines open application port & Ansible role |
| `ExpiresAt` | UTC ISO-8601 (`YYYY-MM-DDTHH:MM:SSZ`) | Future expiry timestamp evaluated by Cron teardown |

## Security & Isolation Controls
- **Workspace State Isolation:** Each lab (`<owner>-<env>`) uses a separate Terraform workspace so destroying an expired lab never affects concurrent active labs.
- **Profile-Aware Firewall Rules:** SSH (`22`) is restricted to `admin_cidr`; application ports (`80` for `web`/`php`, `8080` for `devops`) are restricted to `client_cidr`.
- **Safe Teardown & Locking:** `expire-labs.sh` uses per-lab `flock` files to prevent overlapping cleanup runs and validates metadata before teardown.
- **Repository Hygiene:** `.gitignore` excludes `.terraform/`, `*.tfstate*`, `*.tfvars`, `*.pem`, `.aws/`, and runtime state/log files.

## Quick Start Commands
1. **Provision a lab:**
   `./scripts/provision-lab.sh team-03 dev web 2 "2026-12-30T12:00:00Z"`
2. **Verify tags and landing page:**
   `./scripts/verify-lab.sh team-03-dev`
3. **Manual teardown:**
   `./scripts/destroy-lab.sh team-03-dev`
4. **Enable automatic expiry cron job:**
   `(crontab -l 2>/dev/null; echo "* * * * * $(pwd)/scripts/expire-labs.sh >> $(pwd)/expiry.log 2>&1") | crontab -`
