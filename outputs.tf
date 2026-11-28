# AWS Account ID
output "aws_account_id" {
  description = "AWS account ID"
  value       = data.aws_caller_identity.current.account_id
}

# AWS Region
output "aws_region" {
  description = "AWS deployment region"
  value       = var.aws_region
}

# VPC ID
output "vpc_id" {
  description = "ID of the main VPC"
  value       = module.network.vpc_id
}

# VPC CIDR
output "vpc_cidr" {
  description = "CIDR block of the main VPC"
  value       = module.network.vpc_cidr
}

# Public Subnet ID
output "public_subnet_id" {
  description = "ID of the public subnet"
  value       = module.network.public_subnet_id
}

# Private Subnet ID
output "private_subnet_id" {
  description = "ID of the private subnet"
  value       = module.network.private_subnet_id
}

# Internet Gateway ID
output "internet_gateway_id" {
  description = "ID of the Internet Gateway"
  value       = module.network.internet_gateway_id
}

# Public Route Table ID
output "public_route_table_id" {
  description = "ID of the public route table"
  value       = module.network.public_route_table_id
}

# Private Route Table ID
output "private_route_table_id" {
  description = "ID of the private route table"
  value       = module.network.private_route_table_id
}

# Security Group ID
output "security_group_id" {
  description = "ID of the web security group"
  value       = module.security.security_group_id
}

# EC2 Instance ID
output "ec2_instance_id" {
  description = "ID of the web server EC2 instance"
  value       = module.compute.instance_id
}

# EC2 Private IP
output "ec2_private_ip" {
  description = "Private IP address of the EC2 instance"
  value       = module.compute.private_ip
}

# EC2 Public IP
output "ec2_public_ip" {
  description = "Public IP address of the EC2 instance, if assigned"
  value       = module.compute.public_ip
}

# IAM Role Name
output "ec2_iam_role_name" {
  description = "IAM role attached to the EC2 instance"
  value       = module.compute.iam_role_name
}

# IAM Instance Profile
output "ec2_instance_profile" {
  description = "IAM instance profile attached to EC2"
  value       = module.compute.instance_profile_name
}
