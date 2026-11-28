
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
  value       = aws_vpc.main.id
}

# VPC CIDR
output "vpc_cidr" {
  description = "CIDR block of the main VPC"
  value       = aws_vpc.main.cidr_block
}

# Public Subnet ID
output "public_subnet_id" {
  description = "ID of the public subnet"
  value       = aws_subnet.public.id
}

# Private Subnet ID
output "private_subnet_id" {
  description = "ID of the private subnet"
  value       = aws_subnet.private.id
}

# Internet Gateway ID
output "internet_gateway_id" {
  description = "ID of the Internet Gateway"
  value       = aws_internet_gateway.main.id
}

# Public Route Table ID
output "public_route_table_id" {
  description = "ID of the public route table"
  value       = aws_route_table.public.id
}

# Private Route Table ID
output "private_route_table_id" {
  description = "ID of the private route table"
  value       = aws_route_table.private.id
}

# Security Group ID
output "security_group_id" {
  description = "ID of the web security group"
  value       = aws_security_group.web.id
}

# EC2 Instance ID
output "ec2_instance_id" {
  description = "ID of the web server EC2 instance"
  value       = aws_instance.web.id
}

# EC2 Private IP
output "ec2_private_ip" {
  description = "Private IP address of the EC2 instance"
  value       = aws_instance.web.private_ip
}

# EC2 Public IP
output "ec2_public_ip" {
  description = "Public IP address of the EC2 instance, if assigned"
  value       = aws_instance.web.public_ip
}

# IAM Role Name
output "ec2_iam_role_name" {
  description = "IAM role attached to the EC2 instance"
  value       = aws_iam_role.ec2_ssm.name
}

# IAM Instance Profile
output "ec2_instance_profile" {
  description = "IAM instance profile attached to EC2"
  value       = aws_iam_instance_profile.ec2_ssm.name
}
