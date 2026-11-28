terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Web Security Group
resource "aws_security_group" "web" {
  name        = "terraform-web-sg"
  description = "Security group for Terraform demo web server"
  vpc_id      = var.vpc_id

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
