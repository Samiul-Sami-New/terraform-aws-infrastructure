terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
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
  # Pinned AMI: changing it replaces the instance
  ami           = var.ami_id
  instance_type = var.instance_type

  subnet_id              = var.subnet_id
  vpc_security_group_ids = [var.security_group_id]

  iam_instance_profile = aws_iam_instance_profile.ec2_ssm.name

  # IMDSv2 only (already set on the instance; kept in code so it cannot drift)
  metadata_options {
    http_tokens = "required"
  }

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
