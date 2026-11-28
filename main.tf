terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# AWS Account Information
data "aws_caller_identity" "current" {}

# Network: VPC, subnets, Internet Gateway, route tables
module "network" {
  source = "./modules/network"

  vpc_cidr            = var.vpc_cidr
  public_subnet_cidr  = var.public_subnet_cidr
  private_subnet_cidr = var.private_subnet_cidr
  availability_zone   = var.availability_zone
  environment         = var.environment
}

# Security: web security group and its rules
module "security" {
  source = "./modules/security"

  vpc_id      = module.network.vpc_id
  environment = var.environment
}

# Compute: IAM role for SSM and the EC2 web server
module "compute" {
  source = "./modules/compute"

  ami_id            = var.ami_id
  instance_type     = var.instance_type
  subnet_id         = module.network.public_subnet_id
  security_group_id = module.security.security_group_id
  environment       = var.environment
}
