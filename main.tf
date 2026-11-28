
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

# VPC
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = false

  tags = {
    Name        = "terraform-demo-vpc"
    Environment = var.environment
  }
}

# Public Subnet
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = false

  tags = {
    Name        = "terraform-public-subnet"
    Environment = var.environment
  }
}

# Private Subnet
resource "aws_subnet" "private" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.private_subnet_cidr
  availability_zone = var.availability_zone

  tags = {
    Name        = "terraform-private-subnet"
    Environment = var.environment
  }
}

# Internet Gateway
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name        = "terraform-demo-igw"
    Environment = var.environment
  }
}

# Public Route Table
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name        = "terraform-public-route-table"
    Environment = var.environment
  }
}

# Public Route Table Association
resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# Private Route Table
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name        = "terraform-private-route-table"
    Environment = var.environment
  }
}

# Private Route Table Association
resource "aws_route_table_association" "private" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private.id
}

# Web Security Group
resource "aws_security_group" "web" {
  name        = "terraform-web-sg"
  description = "Security group for Terraform demo web server"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name        = "terraform-web-sg"
    Environment = var.environment
  }
}

# HTTP Ingress Rule
resource "aws_vpc_security_group_ingress_rule" "http" {
  security_group_id = aws_security_group.web.id
  description       = "Allow HTTP traffic"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"

  tags = {
    Environment = var.environment
  }
}

# HTTPS Egress Rule
resource "aws_vpc_security_group_egress_rule" "https" {
  security_group_id = aws_security_group.web.id
  description       = "Allow outbound HTTPS for SSM and package downloads"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"

  tags = {
    Environment = var.environment
  }
}

# IAM Role for EC2 Systems Manager
resource "aws_iam_role" "ec2_ssm" {
  name = "terraform-ec2-ssm-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "ec2.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name        = "terraform-ec2-ssm-role"
    Environment = var.environment
  }
}

# Attach SSM Managed Instance Core Policy
resource "aws_iam_role_policy_attachment" "ec2_ssm" {
  role       = aws_iam_role.ec2_ssm.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# IAM Instance Profile
resource "aws_iam_instance_profile" "ec2_ssm" {
  name = "terraform-ec2-ssm-profile"
  role = aws_iam_role.ec2_ssm.name

  tags = {
    Name        = "terraform-ec2-ssm-profile"
    Environment = var.environment
  }
}

# EC2 Web Server
resource "aws_instance" "web" {
  # Preserve the original EC2 AMI
  ami           = "ami-03c3da4cfa8e8943a"
  instance_type = var.instance_type

  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.web.id]

  iam_instance_profile = aws_iam_instance_profile.ec2_ssm.name

  user_data_replace_on_change = false

  user_data = <<-EOF
    #!/bin/bash
    set -e

    exec > >(tee /var/log/user-data.log) 2>&1

    echo "Starting Apache installation..."

    for attempt in {1..5}; do
      if dnf install -y httpd; then
        echo "Apache installation successful."
        break
      fi

      if [ "$attempt" -eq 5 ]; then
        echo "Apache installation failed after 5 attempts."
        exit 1
      fi

      echo "Installation failed. Retrying in 30 seconds..."
      sleep 30
    done

    systemctl enable --now httpd

    echo "Hello from Terraform EC2!" > /var/www/html/index.html

    echo "Apache deployment completed successfully."
  EOF

  tags = {
    Name        = "terraform-demo-web"
    Environment = var.environment
  }
}
