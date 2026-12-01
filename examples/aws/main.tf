# Example: Flatcar Tailscale Subnet Router on AWS EC2
#
# https://tailscale.com/docs/reference/reference-architectures/aws#subnet-routers

terraform {
  required_version = ">= 1.9.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

variable "subnet_id" {
  description = "Subnet to launch the router into"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR to advertise"
  type        = string
}

variable "tailscale_authkey" {
  type      = string
  sensitive = true
}

locals {
  flatcar_owner_id = "075585003325" # Flatcar (Kinvolk/Microsoft)
}

# Latest Flatcar stable AMI, architecture must match the instance type (arm64 for Graviton)
data "aws_ami" "flatcar_stable_arm" {
  most_recent = true
  owners      = [local.flatcar_owner_id]

  filter {
    name   = "name"
    values = ["Flatcar-stable-*"]
  }

  filter {
    name   = "architecture"
    values = ["arm64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

module "subnet_router_ignition" {
  source = "../.."

  hostname = "aws-subnet-router"
  routes   = [var.vpc_cidr]
  authkey  = var.tailscale_authkey
}

resource "aws_instance" "subnet_router" {
  ami           = data.aws_ami.flatcar_stable_arm.id
  instance_type = "t4g.micro"
  subnet_id     = var.subnet_id
  user_data     = module.subnet_router_ignition.ignition

  # Required for the instance to forward traffic for other addresses
  source_dest_check = false

  # The auth key is single-use, so only apply user data at first boot
  lifecycle {
    ignore_changes = [ami, user_data]
  }

  tags = {
    Name = "tailscale-subnet-router"
  }
}
